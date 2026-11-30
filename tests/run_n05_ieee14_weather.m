function experiment = run_n05_ieee14_weather(profile)
% 用 MATPOWER 参照检验 IEEE 14 节点的天气过程概率和计算耗时。
arguments
    profile (1,1) string {mustBeMember(profile,["full","reuse","smoke"])} = "reuse"
end
tools = run_block_tmm_weather("tools");
[data,setup] = n05_ieee14_weather_data(profile);
config = tools.config;
config.voltageLimit = setup.voltageLimit;
config.stepHours = setup.stepHours;
config.rampQuantile = setup.rampQuantile;
config.emIterations = 400;
config.eigenFloor = 1e-5;
config.scaleOrders = [10 18];
config.normalOrders = [10 16];
config.rampFrequencyOrders = [164 256];
config.rampFrequencyCaps = [45 70];
config.branchNormalOrders = [4 6];
config.correlationOrder = 14;
config.rampFrequencyScale = 3;
config.rampLimitMW = setup.interfaceRampLimitMW;
if profile=="smoke"
    config.emIterations = 60;
    config.scaleOrders = [5 8];
    config.normalOrders = [7 10];
    config.rampFrequencyOrders = [90 130];
    config.rampFrequencyCaps = [35 46];
    config.branchNormalOrders = [3 4];
end
methodFile = fullfile(setup.outputDir,'n05_two_bus_run.json');
if isfile(methodFile)
    twoBus = jsondecode(fileread(methodFile));
    selection = string(twoBus.selected);
elseif profile=="smoke"
    selection = "CopulaBlock";
else
    error('Run run_n05_two_bus_weather before selecting the coupled IEEE 14 model.');
end
assert(ismember(selection,["CopulaBlock","GammaBlock"]),'Unexpected coupled method name.');

[aBranch,aInterface,branchColumns] = selected_power_matrices(data.network);
timer = tic;
reference = empirical_metrics(data.reference,data.plan,aBranch,aInterface,setup);
referenceSummarySeconds = toc(timer);
referenceSeconds = data.referenceSeconds+referenceSummarySeconds;
reference.fitSeconds = 0;
reference.inverseSeconds = referenceSummarySeconds;
methods = ["GMM","TMM","BlockTMM",selection];
periods = 1:setup.hours;
modelParams = struct();
fits = struct();
fitSeconds = zeros(size(methods));
for index = 1:3
    method = methods(index);
    fprintf('IEEE 14 节点拟合 %s。\n',method);
    groups = ones(size(periods));
    if index==3
        groups = setup.phase;
    end
    timer = tic;
    [modelParams.(method),fits.(method)] = tools.fit(data.train,periods,groups,index==1,config);
    fitSeconds(index) = toc(timer);
end
timer = tic;
[coupled,dependence] = n05_fit_scale_dependence(data.train,modelParams.BlockTMM);
couplingSeconds = toc(timer);
modelParams.(selection) = coupled{1+(selection=="GammaBlock")};
fitSeconds(4) = fitSeconds(3)+couplingSeconds;
summary = ieee_summary(reference,reference,"AC",setup,referenceSeconds,0);
detail = ieee_detail(reference,reference,"AC",setup);
measurements = struct();
for index = 1:numel(methods)
    method = methods(index);
    fprintf('IEEE 14 节点计算 %s 的全部时段概率和爬坡分布。\n',method);
    options = config;
    if selection=="GammaBlock" && method==selection
        options.scaleOrders = [6 10];
    end
    timer = tic;
    coarse = ieee_probabilities(modelParams.(method),data.plan,aInterface,branchColumns,data.network,setup,options,tools,1);
    coarseSeconds = toc(timer);
    timer = tic;
    result = ieee_probabilities(modelParams.(method),data.plan,aInterface,branchColumns,data.network,setup,options,tools,2);
    result.inverseSeconds = toc(timer);
    result.fitSeconds = fitSeconds(index);
    measure = refinement_difference(result,coarse);
    setupSeconds = data.anchorSeconds+data.trainSeconds+fitSeconds(index);
    summary = [summary;ieee_summary(result,reference,method,setup,referenceSeconds,setupSeconds)]; %#ok<AGROW>
    detail = [detail;ieee_detail(result,reference,method,setup)]; %#ok<AGROW>
    measurements.(method) = struct('fineSeconds',result.inverseSeconds,'coarseSeconds',coarseSeconds, ...
        'scaleOrders',options.scaleOrders,'marginalBranchOrder',options.branchNormalOrders, ...
        'fineVersusCoarse',measure,'fitSeconds',fitSeconds(index),'fromAnchorsToResultSeconds',setupSeconds+result.inverseSeconds, ...
        'frechetDeparture',[result.nodeFrechet,result.branchFrechet]);
    fprintf('%s 拟合 %.3f 秒，细求积 %.3f 秒，节点时长方差 %.3f，支路时长方差 %.3f。\n', ...
        method,fitSeconds(index),result.inverseSeconds,result.nodeVariance,result.branchVariance);
end
disp(summary)
experiment = struct('setup',rmfield(setup,{'matpowerRoot','outputDir','archive'}), ...
    'referenceACSeconds',data.referenceSeconds,'referenceMetricSeconds',referenceSummarySeconds, ...
    'referenceTotalSeconds',referenceSeconds,'referenceInfo',data.referenceInfo, ...
    'trainMapSeconds',data.trainSeconds,'anchorSeconds',data.anchorSeconds, ...
    'trainInfo',data.trainInfo,'mapCheck',data.mapCheck, ...
    'limitedStates',[data.trainLimitedStateCount,data.refLimitedStateCount,data.nominalLimitedStateCount], ...
    'matlabVersion',version,'selected',selection,'coupling',dependence, ...
    'fits',fits,'methods',measurements,'acReference',reference, ...
    'referenceStdErrors',reference.standardErrors);
if profile~="smoke"
    writetable(summary,fullfile(setup.outputDir,'n05_ieee14_summary.csv'));
    writetable(detail,fullfile(setup.outputDir,'n05_ieee14_detail.csv'));
    writelines(string(jsonencode(experiment,PrettyPrint=true)),fullfile(setup.outputDir,'n05_ieee14_run.json'));
end
end

function [observedBranch,interface,branchColumns] = selected_power_matrices(network)
width = 2*numel(network.featureBuses)+1;
interface = zeros(width);
for index = 1:size(network.branches,1)
    [present,local] = ismember(network.branches(index,:),network.featureBuses);
    assert(all(present),'All branch terminals must belong to the voltage projection.');
    first = 2*local(1)-1:2*local(1);
    second = 2*local(2)-1:2*local(2);
    matrix = zeros(width);
    matrix(first,first) = real(network.branchSelf(index))*eye(2);
    g = real(network.branchRemote(index));
    b = imag(network.branchRemote(index));
    matrix(first,second) = [g -b;b g]/2;
    matrix(second,first) = matrix(first,second)';
    matrix = matrix*network.baseMVA;
    interface = interface+matrix;
    if index==network.monitoredBranchIndex
        observedBranch = matrix;
        branchColumns = [first,second];
    end
end
end

function result = empirical_metrics(states,plan,aBranch,aInterface,setup)
[n,dimension] = size(states);
width = dimension/setup.hours;
v = reshape(states,n,width,setup.hours);
pPlan = plan(width:width:end);
voltage2 = squeeze(v(:,5,:).^2+v(:,6,:).^2);
branch = zeros(n,setup.hours);
section = branch;
for t = 1:setup.hours
    x = v(:,:,t);
    branch(:,t) = sum((x*aBranch).*x,2);
    section(:,t) = sum((x*aInterface).*x,2);
end
nodeEvent = voltage2<setup.voltageLimit^2;
branchEvent = branch>setup.branchLimitMW;
result.pNode = mean(nodeEvent,1);
result.pBranch = mean(branchEvent,1);
result.jointNode = (double(nodeEvent)'*double(nodeEvent))/n;
result.jointBranch = (double(branchEvent)'*double(branchEvent))/n;
result.nodeDurationMean = setup.stepHours*sum(result.pNode);
result.branchDurationMean = setup.stepHours*sum(result.pBranch);
nodeDuration = setup.stepHours*sum(nodeEvent,2);
branchDuration = setup.stepHours*sum(branchEvent,2);
result.nodeVariance = var(nodeDuration,1);
result.branchVariance = var(branchDuration,1);
interfaceRamp = diff(section,1,2);
slackRamp = diff(states(:,width:width:end),1,2)-diff(pPlan);
result.interfaceP = mean(interfaceRamp>setup.interfaceRampLimitMW,1);
result.slackP = mean(slackRamp>setup.slackRampLimitMW,1);
[sectionSorted,slackSorted] = deal(sort(interfaceRamp,1),sort(slackRamp,1));
at = ceil(n*setup.rampQuantile);
result.interfaceQ = sectionSorted(at,:);
result.slackQ = slackSorted(at,:);
rankSpread = ceil(1.96*sqrt(n*setup.rampQuantile*(1-setup.rampQuantile)));
bounds = [max(1,at-rankSpread) min(n,at+rankSpread)];
result.standardErrors = struct('sampleSize',n,'pNode',sqrt(result.pNode.*(1-result.pNode)/n), ...
    'pBranch',sqrt(result.pBranch.*(1-result.pBranch)/n), ...
    'jointNode',sqrt(result.jointNode.*(1-result.jointNode)/n), ...
    'jointBranch',sqrt(result.jointBranch.*(1-result.jointBranch)/n), ...
    'nodeVariance',std((nodeDuration-mean(nodeDuration)).^2)/sqrt(n), ...
    'branchVariance',std((branchDuration-mean(branchDuration)).^2)/sqrt(n), ...
    'interfaceQ99RankInterval',sectionSorted(bounds,:),'slackQ99RankInterval',slackSorted(bounds,:));
end

function result = ieee_probabilities(model,plan,aInterface,branchColumns,network,setup,config,tools,level)
rules = tools.rules(config,level);
model = tools.prepareScales(model,rules.scaleOrder);
n = setup.hours;
result = struct('pNode',zeros(1,n),'pBranch',zeros(1,n), ...
    'jointNode',zeros(n),'jointBranch',zeros(n),'interfaceP',zeros(1,n-1), ...
    'interfaceQ',zeros(1,n-1),'slackP',zeros(1,n-1),'slackQ',zeros(1,n-1));
[singleNodes,singleWeights] = normal_tensor(config.branchNormalOrders(level),2);
[pairNodes,pairWeights] = normal_tensor(config.branchNormalOrders(level),4);
fourierA = blkdiag(-aInterface(1:6,1:6),aInterface(1:6,1:6))/config.rampFrequencyScale;
planSlack = plan(model.width:model.width:end);
for a = 1:n
    query = tools.select(model,a,[5,6]);
    result.pNode(a) = tools.voltageProbability(query,config,rules);
    query = tools.select(model,a,branchColumns);
    result.pBranch(a) = branch_probability(query,network,setup,rules,singleNodes,singleWeights);
    for b = a+1:n
        query = tools.select(model,[a,b],[5,6]);
        result.jointNode(a,b) = tools.voltageProbability(query,config,rules);
        query = tools.select(model,[a,b],branchColumns);
        result.jointBranch(a,b) = branch_probability(query,network,setup,rules,pairNodes,pairWeights);
        if b==a+1
            query = tools.select(model,[a,b],1:6);
            [result.interfaceP(a),result.interfaceQ(a)] = tools.quadraticRamp(query,config,rules,fourierA,zeros(12,1),0);
            query = tools.select(model,[a,b],model.width);
            [result.slackP(a),result.slackQ(a)] = slack_ramp(query,planSlack(b)-planSlack(a),setup);
        end
    end
end
result.jointNode = result.jointNode+result.jointNode'+diag(result.pNode);
result.jointBranch = result.jointBranch+result.jointBranch'+diag(result.pBranch);
[result.nodeVariance,result.nodeFrechet] = duration_variance(result.pNode,result.jointNode,setup);
[result.branchVariance,result.branchFrechet] = duration_variance(result.pBranch,result.jointBranch,setup);
result.nodeDurationMean = sum(result.pNode)*setup.stepHours;
result.branchDurationMean = sum(result.pBranch)*setup.stepHours;
end

function [variance,departure] = duration_variance(p,joint,setup)
lo = max(p+p'-1,0);
hi = min(p,p');
departure = max([0;lo(:)-joint(:);joint(:)-hi(:)]);
assert(departure<1e-3,'The indicator joint probabilities do not satisfy the Frechet bounds.');
variance = setup.stepHours^2*sum(joint-p'*p,'all');
assert(variance>=0,'The estimated duration variance is negative.');
end

function [points,weight] = normal_tensor(order,dimension)
off = sqrt(1:order-1);
[axes,z] = eig(diag(off,1)+diag(off,-1),'vector');
w = axes(1,:)'.^2;
nodes = repmat({z},1,dimension);
weights = repmat({w},1,dimension);
[grid{1:dimension}] = ndgrid(nodes{:});
[wGrid{1:dimension}] = ndgrid(weights{:});
points = cell2mat(cellfun(@(x)x(:),grid,UniformOutput=false));
weight = prod(cell2mat(cellfun(@(x)x(:),wGrid,UniformOutput=false)),2);
end

function p = branch_probability(query,network,setup,rules,nodes,weights)
periods = size(query.roots,2);
a = 1:4:4*periods;
send = reshape([a;a+1],1,[]);
recv = reshape([a+2;a+3],1,[]);
branch = network.monitoredBranchIndex;
self = real(network.branchSelf(branch))*network.baseMVA;
g = real(network.branchRemote(branch))*network.baseMVA;
b = imag(network.branchRemote(branch))*network.baseMVA;
p = 0;
use = find(query.scaleWeights>1e-14);
for k = 1:numel(query.weights)
    base = query.scatter(:,:,k);
    mu = query.means(k,:);
    root = chol(base(send,send),'lower');
    regression = base(recv,send)/root';
    conditional = base(recv,recv)-regression*regression';
    movementS = nodes*root';
    movementR = nodes*regression';
    estimate = 0;
    for start = 1:120:numel(use)
        ix = use(start:min(start+119,numel(use)));
        nSize = numel(weights);
        threshold = zeros(nSize*numel(ix),periods);
        coefficients = cell(1,periods);
        directionVariance = cell(1,periods);
        for period = 1:periods
            scale = query.roots(ix,period)';
            realS = mu(send(2*period-1))+movementS(:,2*period-1).*scale;
            imagS = mu(send(2*period))+movementS(:,2*period).*scale;
            realR = mu(recv(2*period-1))+movementR(:,2*period-1).*scale;
            imagR = mu(recv(2*period))+movementR(:,2*period).*scale;
            h1 = g*realS+b*imagS;
            h2 = g*imagS-b*realS;
            coefficients{period} = [h1(:),h2(:)];
            pos = 2*period-1:2*period;
            h = coefficients{period};
            sd = sqrt(sum((h*conditional(pos,pos)).*h,2));
            directionVariance{period} = sd;
            meanPower = self*(realS.^2+imagS.^2)+h1.*realR+h2.*imagR;
            scaleAtNode = reshape(repmat(scale,nSize,1),[],1);
            threshold(:,period) = (meanPower(:)-setup.branchLimitMW)./(sd.*scaleAtNode);
        end
        if periods==1
            conditionalProbability = unit_normal(threshold);
        else
            off = conditional(1:2,3:4);
            rho = sum((coefficients{1}*off).*coefficients{2},2)./ ...
                (directionVariance{1}.*directionVariance{2});
            conditionalProbability = bivariate_normal_rows(threshold,rho,rules);
        end
        estimate = estimate+(weights'*reshape(conditionalProbability,nSize,[]))*query.scaleWeights(ix);
    end
    p = p+query.weights(k)*estimate;
end
end

function p = bivariate_normal_rows(x,rho,rules)
a = x(:,1);
b = x(:,2);
theta = asin(max(-1+eps,min(1-eps,rho)));
sine = sin(theta*rules.angleNodes');
cosine2 = 1-sine.^2;
kernel = exp(-0.5*((a-b.*sine).^2./cosine2+b.^2));
p = unit_normal(a).*unit_normal(b)+theta.*(kernel*rules.angleWeights)/(2*pi);
end

function p = unit_normal(x)
p = erfc(-x/sqrt(2))/2;
end

function [probability,q99] = slack_ramp(query,planned,setup)
count = numel(query.weights);
means = query.means(:,2)-query.means(:,1)-planned;
deviation = zeros(size(query.roots,1),count);
x = query.roots(:,1);
y = query.roots(:,2);
for component = 1:count
    R = query.scatter(:,:,component);
    deviation(:,component) = sqrt(R(1,1)*x.^2+R(2,2)*y.^2-2*R(1,2)*x.*y);
end
mass = query.scaleWeights*query.weights;
survival = @(u)sum(mass.*unit_normal((means'-u)./deviation),'all');
probability = survival(setup.slackRampLimitMW);
q99 = fzero(@(u)survival(u)-(1-setup.rampQuantile),[-300,300]);
end

function row = ieee_summary(result,actual,method,setup,referenceSeconds,setupSeconds)
cross = diff(setup.phase)~=0;
errorNode = diag(result.jointNode-actual.jointNode,1);
errorBranch = diag(result.jointBranch-actual.jointBranch,1);
row = table(method,mean(abs(result.pNode-actual.pNode)),mean(abs(result.pBranch-actual.pBranch)), ...
    mean(abs(errorNode)),mean(abs(errorNode(cross))),mean(abs(errorBranch)),mean(abs(errorBranch(cross))), ...
    result.nodeDurationMean,result.nodeVariance,result.nodeVariance-actual.nodeVariance, ...
    result.branchDurationMean,result.branchVariance,result.branchVariance-actual.branchVariance, ...
    mean(abs(result.interfaceQ-actual.interfaceQ)),mean(abs(result.interfaceP-actual.interfaceP)), ...
    mean(abs(result.slackQ-actual.slackQ)),mean(abs(result.slackP-actual.slackP)), ...
    mean(abs(result.interfaceQ(cross)-actual.interfaceQ(cross))), ...
    mean(abs(result.slackQ(cross)-actual.slackQ(cross))),result.fitSeconds,result.inverseSeconds, ...
    referenceSeconds/result.inverseSeconds,referenceSeconds/(setupSeconds+result.inverseSeconds), ...
    VariableNames=["Method","NodeMarginalMAE","BranchMarginalMAE","NodeConsecutiveMAE","NodeBoundaryMAE", ...
    "BranchConsecutiveMAE","BranchBoundaryMAE","NodeDurationMeanH","NodeDurationVarianceH2","NodeVarianceErrorH2", ...
    "BranchDurationMeanH","BranchDurationVarianceH2","BranchVarianceErrorH2","InterfaceQ99MAEMW","InterfaceProbabilityMAE", ...
    "SlackQ99MAEMW","SlackProbabilityMAE","InterfaceBoundaryQ99MAEMW","SlackBoundaryQ99MAEMW", ...
    "FitSeconds","InverseSeconds","InferenceSpeedup","EndToEndSpeedup"]);
if method=="AC"
    row.InferenceSpeedup = 1;
    row.EndToEndSpeedup = 1;
end
end

function detail = ieee_detail(result,actual,method,setup)
n = setup.hours;
[first,second] = find(triu(true(n),1));
indices = sub2ind([n,n],first,second);
k = (1:n-1)';
tags = [repmat("node_low",n,1);repmat("branch_high",n,1); ...
    repmat("node_joint",numel(first),1);repmat("branch_joint",numel(first),1); ...
    repelem(["interface_ramp_q99";"interface_ramp_probability";"slack_ramp_q99";"slack_ramp_probability"],n-1)];
x = [(1:n)';(1:n)';first;first;k;k;k;k];
y = [(1:n)';(1:n)';second;second;k+1;k+1;k+1;k+1];
estimate = [result.pNode';result.pBranch';result.jointNode(indices);result.jointBranch(indices); ...
    result.interfaceQ';result.interfaceP';result.slackQ';result.slackP'];
value = [actual.pNode';actual.pBranch';actual.jointNode(indices);actual.jointBranch(indices); ...
    actual.interfaceQ';actual.interfaceP';actual.slackQ';actual.slackP'];
detail = table(repmat(method,numel(x),1),tags,x,y,estimate,value,estimate-value, ...
    VariableNames=["Method","Metric","FirstHour","SecondHour","Estimate","Reference","SignedError"]);
end

function difference = refinement_difference(fine,coarse)
difference = struct('nodeMarginal',max(abs(fine.pNode-coarse.pNode)), ...
    'branchMarginal',max(abs(fine.pBranch-coarse.pBranch)), ...
    'nodeJoint',max(abs(fine.jointNode-coarse.jointNode),[],'all'), ...
    'branchJoint',max(abs(fine.jointBranch-coarse.jointBranch),[],'all'), ...
    'nodeVarianceH2',abs(fine.nodeVariance-coarse.nodeVariance), ...
    'branchVarianceH2',abs(fine.branchVariance-coarse.branchVariance), ...
    'interfaceQ99MW',max(abs(fine.interfaceQ-coarse.interfaceQ)), ...
    'interfaceProbability',max(abs(fine.interfaceP-coarse.interfaceP)), ...
    'slackQ99MW',max(abs(fine.slackQ-coarse.slackQ)), ...
    'slackProbability',max(abs(fine.slackP-coarse.slackP)));
end
