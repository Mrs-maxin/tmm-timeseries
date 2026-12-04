function tools = run_block_tmm_weather(profile)
% 本算例比较两节点完整天气过程的四种电压分布，登记于研究记录 N04。
arguments
    profile (1,1) string {mustBeMember(profile,["full","smoke","tools"])} = "full"
end

config.hours = 12;
config.stepHours = 1;
config.phase = repelem(1:3,4);
config.shortWindow = 3;
config.components = 2;
config.trainCount = 3600;
config.referenceCount = 350000;
config.trainSeed = 81931;
config.referenceSeed = 51973;
config.emIterations = 400;
config.emTolerance = 1e-7;
config.eigenFloor = 1e-5;
config.correlationShrinkage = 0.01;
config.nuBounds = [4.25, 100];
config.scaleOrders = [8, 14, 26];
config.normalOrders = [9, 12, 18];
config.rampFrequencyOrders = [120, 180, 280];
config.rampFrequencyCaps = [32, 40, 56];
config.correlationOrder = 12;
config.cfAuditOrder = 64;
config.cfAuditCap = 28;
config.cfAuditPairs = [5, 6; 8, 9];
config.impedance = 0.035 + 0.22i;
config.baseMVA = 100;
config.voltageLimit = 0.95;
config.rampLimitMW = 15;
config.rampQuantile = 0.99;
config.rampFrequencyScale = 10;
config.voltageFrequencyScale = 0.025;
config.acTolerance = 1e-12;
config.probabilityTolerance = 3e-4;
config.cfTolerance = 2e-7;
config.modes = ["stage_specific","shared_shock"];
config.outputDir = fullfile(fileparts(mfilename('fullpath')),'block_tmm_weather');
tools = [];
if profile == "tools"
    tools = struct('config',config,'acWeather',@ac_weather,'empirical',@empirical_metrics, ...
        'fit',@fit_stage_mixture,'evaluate',@model_metrics,'compare',@numerical_difference, ...
        'summary',@summarize,'detail',@detailed_metrics,'rules',@integration_rules, ...
        'prepareScales',@prepare_scales,'select',@select_periods,'voltageProbability',@voltage_probability, ...
        'quadraticRamp',@quadratic_ramp,'laguerre',@scale_rule,'legendre',@legendre_rule, ...
        'positiveCovariance',@positive_covariance);
    return
end
if profile == "smoke"
    config.trainCount = 380;
    config.referenceCount = 8000;
    config.emIterations = 30;
    config.scaleOrders = [5, 6, 10];
    config.normalOrders = [7, 8, 12];
    config.rampFrequencyOrders = [70, 84, 120];
    config.rampFrequencyCaps = [23, 28, 35];
    config.cfAuditOrder = 36;
    config.cfAuditPairs = [8, 9];
    config.modes = "stage_specific";
end

for mode = config.modes
    fprintf('计算天气过程 %s。\n', mode);
    timer = tic;
    [train,trainPower,trainResidual,trainSolveSeconds] = ac_weather(config,mode,config.trainSeed,config.trainCount);
    trainSeconds = toc(timer);
    timer = tic;
    [reference,referencePower,refResidual,referenceSolveSeconds] = ac_weather(config,mode,config.referenceSeed,config.referenceCount);
    acSeconds = toc(timer);
    timer = tic;
    empirical = empirical_metrics(reference,referencePower,config);
    referenceMetricSeconds = toc(timer);
    assert(max(trainResidual,refResidual) < config.acTolerance, ...
        'Two-bus AC residual exceeds config.acTolerance.');
    assert(all(isfinite(trainPower),"all"), 'The training trajectory contains invalid AC power.');

    empirical.fitSeconds = 0;
    empirical.inverseSeconds = acSeconds + referenceMetricSeconds;
    methods = ["GMM","TMM","ShortTMM","BlockTMM"];
    summary = summarize(empirical,empirical,"AC",mode,config);
    detail = detailed_metrics(empirical,empirical,"AC",mode,config);
    records = struct([]);
    for method = methods
        fprintf('拟合 %s。\n',method);
        timer = tic;
        [models,fitInfo] = fit_weather_models(train,method,config);
        fitSeconds = toc(timer);
        fprintf('计算 %s 的越限与爬坡分布。\n',method);
        timer = tic;
        fast = model_metrics(models,config,1);
        fastSeconds = toc(timer);
        timer = tic;
        coarse = model_metrics(models,config,2);
        coarseSeconds = toc(timer);
        timer = tic;
        result = model_metrics(models,config,3);
        result.inverseSeconds = toc(timer);
        result.fitSeconds = fitSeconds;
        convergence = numerical_difference(result,coarse);
        fastDifference = numerical_difference(result,fast);
        fprintf('%s 拟合 %.3f 秒，概率与分位数 %.3f 秒，联合概率两级差 %.3g。\n', ...
            method,fitSeconds,result.inverseSeconds,convergence(2));
        summary = [summary; summarize(result,empirical,method,mode,config)]; %#ok<AGROW>
        detail = [detail; detailed_metrics(result,empirical,method,mode,config)]; %#ok<AGROW>
        record = struct('method',method,'fit',fitInfo,'quadratureDifference',convergence, ...
            'frechetDeparture',result.frechetDeparture,'cfAudit',struct([]), ...
            'fastDifference',fastDifference,'integrationSeconds',[fastSeconds,coarseSeconds,result.inverseSeconds]);
        if method == "BlockTMM"
            timer = tic;
            record.cfAudit = audit_joint_cf(models{1},config,result);
            record.cfAuditSeconds = toc(timer);
            assert(max([record.cfAudit.absoluteDifference]) < config.cfTolerance, ...
                'The two-dimensional characteristic function and disk integral disagree beyond config.cfTolerance.');
        else
            record.cfAuditSeconds = 0;
        end
        records = [records; record]; %#ok<AGROW>
    end

    fprintf('独立参照的输入生成和潮流求解共耗时 %.3f 秒，指标统计耗时 %.3f 秒。\n', ...
        acSeconds,referenceMetricSeconds);
    disp(summary)
    if profile == "full"
        if ~isfolder(config.outputDir)
            mkdir(config.outputDir);
        end
        prefix = fullfile(config.outputDir,"weather_" + mode);
        writetable(summary,prefix + "_summary.csv");
        writetable(detail,prefix + "_detail.csv");
        metadata.config = rmfield(config,{'outputDir','impedance'});
        metadata.config.impedanceRealImaginary = [real(config.impedance),imag(config.impedance)];
        metadata.mode = mode;
        metadata.matlabVersion = version;
        metadata.architecture = computer;
        metadata.acResidual = [trainResidual,refResidual];
        metadata.acSeconds = [trainSeconds,acSeconds,referenceMetricSeconds];
        metadata.acSolveSeconds = [trainSolveSeconds,referenceSolveSeconds];
        metadata.fitAndQuadrature = records;
        metadata.voltageTimeProbabilitySE = empirical.pSE;
        metadata.jointProbabilitySE = empirical.jointSE;
        metadata.durationMeanSE = empirical.durationMeanSE;
        metadata.durationVarianceSE = empirical.durationVarianceSE;
        metadata.rampProbabilitySE = empirical.rampPSE;
        metadata.rampQuantileCI = empirical.rampQCI;
        writelines(string(jsonencode(metadata,PrettyPrint=true)),prefix + "_run.json");
    end
end
end

function difference = numerical_difference(first,second)
difference = [max(abs(first.p-second.p)),max(abs(first.joint-second.joint),[],"all"), ...
    abs(first.durationVariance-second.durationVariance), ...
    max(abs(first.rampP-second.rampP)),max(abs(first.rampQ-second.rampQ))];
end

function [states,receivingMW,maxResidual,solveSeconds] = ac_weather(config,mode,seed,count)
rng(seed,"twister");
hours = config.hours;
phase = config.phase;
pBase = [.30 .32 .33 .34 .35 .38 .43 .45 .47 .48 .46 .43];
pSigma = [.042 .045 .048 .048 .055 .063 .070 .075 .100 .107 .098 .082];
timeCorr = toeplitz(0.73.^(0:hours-1));
stageNu = [55, 9, 4.6];
if mode == "shared_shock"
    scale = (6.5-2)./(2*randg(6.5/2,count,1));
else
    stageScale = zeros(count,3);
    for stage = 1:3
        stageScale(:,stage) = (stageNu(stage)-2)./(2*randg(stageNu(stage)/2,count,1));
    end
    scale = stageScale(:,phase);
end
severe = rand(count,1)<0.29;
shift = severe.*[.022 .023 .025 .028 .032 .043 .052 .055 .062 .067 .052 .045];
spread = (0.90+0.28*severe).*sqrt(scale);
activeNoise = randn(count,hours)*chol(timeCorr);
reactiveNoise = 0.24*activeNoise+sqrt(1-0.24^2)*randn(count,hours)*chol(timeCorr);
demandP = pBase + shift + 0.38*tanh(pSigma.*spread.*activeNoise/0.38);
demandQ = 0.30*demandP + 0.055*tanh(0.012*spread.*reactiveNoise/0.055);

timer = tic;
netInjection = -demandP - 1i*demandQ;
product = conj(config.impedance).*netInjection;
imaginary = -imag(product);
discriminant = 1 + 4*(real(product)-imaginary.^2);
assert(all(discriminant>0,"all"), 'The high-voltage AC solution does not exist for all inputs.');
realPart = (1+sqrt(discriminant))/2;
voltage = complex(realPart,imaginary);
computedInjection = voltage.*conj((voltage-1)/config.impedance);
maxResidual = max(abs(netInjection-computedInjection),[],"all");
receivingMW = -real(computedInjection)*config.baseMVA;
solveSeconds = toc(timer);
y = 1/config.impedance;
checkPower = config.baseMVA*(real(y)*(realPart-realPart.^2-imaginary.^2)+imag(y)*imaginary);
assert(max(abs(checkPower-receivingMW),[],"all") < config.baseMVA*config.acTolerance, ...
    'The receiving-end quadratic power expression differs from the exact AC power.');
states = zeros(count,2*hours);
states(:,1:2:end) = realPart;
states(:,2:2:end) = imaginary;
end

function result = empirical_metrics(states,power,config)
count = size(states,1);
iv = states(:,1:2:end).^2 + states(:,2:2:end).^2 < config.voltageLimit^2;
result.p = mean(iv,1);
result.joint = (double(iv)' * double(iv))/count;
result.pSE = sqrt(result.p.*(1-result.p)/count);
result.jointSE = sqrt(result.joint.*(1-result.joint)/count);
duration = config.stepHours*sum(iv,2);
result.durationMean = mean(duration);
result.durationVariance = var(duration,1);
result.durationMeanSE = std(duration,0)/sqrt(count);
result.durationVarianceSE = std((duration-result.durationMean).^2,0)/sqrt(count);
ramp = diff(power,1,2);
result.rampP = mean(ramp>config.rampLimitMW,1);
result.rampPSE = sqrt(result.rampP.*(1-result.rampP)/count);
sortedRamp = sort(ramp,1);
probability = config.rampQuantile;
index = ceil(count*probability);
rankRadius = ceil(1.96*sqrt(count*probability*(1-probability)));
result.rampQ = sortedRamp(index,:);
result.rampQCI = [sortedRamp(max(1,index-rankRadius),:); ...
    sortedRamp(min(count,index+rankRadius),:)];
end

function [models,fitInfo] = fit_weather_models(states,method,config)
models = {};
fitInfo = struct([]);
if method == "ShortTMM"
    for start = 1:config.shortWindow:config.hours
        periods = start:start+config.shortWindow-1;
        [models{end+1},fitInfo(end+1).window] = fit_stage_mixture( ...
            states(:,voltage_columns(periods)),periods,ones(size(periods)),false,config); %#ok<AGROW>
    end
    return
end
periods = 1:config.hours;
groups = ones(size(periods));
if method == "BlockTMM"
    groups = config.phase;
end
[models{1},fitInfo(1).window] = fit_stage_mixture(states,periods,groups,method=="GMM",config);
end

function columns = voltage_columns(periods,width,localColumns)
if nargin<2
    width = 2;
end
if nargin<3
    localColumns = 1:width;
end
columns = reshape((periods(:)'-1)*width+localColumns(:),1,[]);
end

function [model,diagnostic] = fit_stage_mixture(states,periods,groups,gaussian,config)
width = size(states,2)/numel(periods);
assert(width==fix(width) && width>0,'Each time period must have the same number of voltage coordinates.');
offset = mean(states,1);
normalizer = std(states,0,1);
assert(all(normalizer>0), 'Training voltage coordinates must have positive variance.');
samples = (states-offset)./normalizer;
[~,dimension] = size(samples);
componentCount = config.components;
groupCount = max(groups);
blocks = arrayfun(@(group)voltage_columns(find(groups==group),width), ...
    1:groupCount,UniformOutput=false);
initialCovariance = positive_covariance(cov(samples,1),config.eigenFloor);
initialMean = mean(samples,2);
cuts = quantile(initialMean,(1:componentCount-1)/componentCount);
labels = 1+sum(initialMean>cuts,2);
means = zeros(componentCount,dimension);
scatter = repmat(initialCovariance,1,1,componentCount);
for component = 1:componentCount
    means(component,:) = mean(samples(labels==component,:),1);
end
weights = ones(1,componentCount)/componentCount;
nu = 12*ones(1,groupCount);
if gaussian
    nu(:) = Inf;
end
history = nan(config.emIterations,1);
converged = false;
for iteration = 1:config.emIterations
    [posterior,precision,~,history(iteration)] = ...
        block_posterior(samples,weights,means,scatter,nu,blocks);
    if iteration>1 && abs(history(iteration)-history(iteration-1)) ...
            <= config.emTolerance*(1+abs(history(iteration-1)))
        converged = true;
        break
    end
    weights = mean(posterior,1);
    assert(all(weights>1e-4),'A fitted mixture component is numerically empty.');
    for block = 1:groupCount
        columns = blocks{block};
        w = posterior.*precision(:,:,block);
        for component = 1:componentCount
            means(component,columns) = (w(:,component)'*samples(:,columns))/sum(w(:,component));
        end
        residual = samples(:,columns);
        localScatter = zeros(numel(columns),numel(columns),componentCount);
        for component = 1:componentCount
            centered = residual-means(component,columns);
            localScatter(:,:,component) = positive_covariance( ...
                centered'*(w(:,component).*centered)/sum(posterior(:,component)),config.eigenFloor);
        end
        scatter(columns,columns,:) = localScatter;
        if ~gaussian
            oldNu = nu(block);
            standardScatter = localScatter*((oldNu-2)/oldNu);
            nu(block) = profile_degrees(residual,means(:,columns),standardScatter, ...
                posterior,config.nuBounds,oldNu);
            % 自由度更新后按单位均值尺度约定换算散布。
            scatter(columns,columns,:) = standardScatter*(nu(block)/(nu(block)-2));
        end
    end
end
[posterior,precision,halfPrecision,finalLikelihood] = ...
    block_posterior(samples,weights,means,scatter,nu,blocks);

if groupCount>1
    for component = 1:componentCount
        centered = samples-means(component,:);
        w = posterior(:,component);
        moment = zeros(dimension);
        for a = 1:groupCount
            left = blocks{a};
            for b = a:groupCount
                right = blocks{b};
                if a==b
                    transformedWeight = w.*precision(:,component,a);
                else
                    transformedWeight = w.*halfPrecision(:,component,a).*halfPrecision(:,component,b);
                end
                value = centered(:,left)'*(transformedWeight.*centered(:,right))/sum(w);
                moment(left,right) = value;
                moment(right,left) = value';
            end
        end
        moment = positive_covariance(moment,config.eigenFloor);
        recoloring = zeros(dimension);
        fittedWithin = zeros(dimension);
        for block = 1:groupCount
            ix = blocks{block};
            leftRoot = chol(scatter(ix,ix,component),'lower');
            rightRoot = chol(moment(ix,ix),'lower');
            recoloring(ix,ix) = leftRoot/rightRoot;
            fittedWithin(ix,ix) = scatter(ix,ix,component);
        end
        aligned = recoloring*moment*recoloring';
        % 使用估计的块内散布，并向这些块组成的正定目标收缩。
        shrinkage = config.correlationShrinkage;
        aligned = (1-shrinkage)*aligned + shrinkage*fittedWithin;
        scatter(:,:,component) = positive_covariance(aligned,config.eigenFloor);
    end
end
minEigen = zeros(1,componentCount);
for component = 1:componentCount
    minEigen(component) = min(eig(scatter(:,:,component)));
    scatter(:,:,component) = (normalizer'*normalizer).*scatter(:,:,component);
    [~,failed] = chol(scatter(:,:,component));
    assert(failed==0,'Estimated voltage covariance must be strictly positive definite.');
end
model = struct('periods',periods,'groups',groups,'weights',weights, ...
    'means',means.*normalizer+offset,'scatter',scatter,'nu',nu,'width',width);
diagnostic = struct('periods',periods,'nu',nu,'gaussian',gaussian,'weights',weights, ...
    'standardizedMinEigenvalue',minEigen,'iterations',iteration, ...
    'converged',converged,'initialLogLikelihood',history(1), ...
    'finalLogLikelihood',finalLikelihood, ...
    'minLikelihoodStep',min([0;diff([history(1:iteration);finalLikelihood])]));
end

function [posterior,precision,halfPrecision,logLikelihood] = ...
    block_posterior(samples,weights,means,scatter,nu,blocks)

[count,~] = size(samples);
components = numel(weights);
score = repmat(log(weights),count,1);
precision = ones(count,components,numel(blocks));
halfPrecision = precision;
for block = 1:numel(blocks)
    ix = blocks{block};
    n = numel(ix);
    for component = 1:components
        root = chol(scatter(ix,ix,component));
        squared = sum(((samples(:,ix)-means(component,ix))/root).^2,2);
        logDet = sum(log(diag(root)));
        if isinf(nu(block))
            score(:,component) = score(:,component)-0.5*n*log(2*pi)-logDet-0.5*squared;
        else
            degrees = nu(block);
            shape = (degrees+n)/2;
            rate = (degrees-2+squared)/2;
            precision(:,component,block) = shape./rate;
            halfPrecision(:,component,block) = exp(gammaln(shape+0.5)-gammaln(shape))./sqrt(rate);
            score(:,component) = score(:,component)+gammaln(shape)-gammaln(degrees/2) ...
                -0.5*n*log((degrees-2)*pi)-logDet-shape*log1p(squared/(degrees-2));
        end
    end
end
maxScore = max(score,[],2);
normalizer = sum(exp(score-maxScore),2);
posterior = exp(score-maxScore)./normalizer;
logLikelihood = sum(maxScore+log(normalizer));
end

function degrees = profile_degrees(samples,means,scaledScatter,posterior,bounds,oldNu)
[count,n] = size(samples);
components = size(means,1);
squared = zeros(count,components);
for component = 1:components
    squared(:,component) = sum(((samples-means(component,:))/chol(scaledScatter(:,:,component))).^2,2);
end
objective = @(v) -(gammaln((v+n)/2)-gammaln(v/2)-0.5*n*log(v) ...
    -(v+n)*sum(posterior.*log1p(squared/v),"all")/(2*count));
interior = fminbnd(objective,bounds(1),bounds(2));
candidates = [bounds,interior,oldNu];
[~,best] = min(arrayfun(objective,candidates));
degrees = candidates(best);
end

function corrected = positive_covariance(matrix,floorValue)
[vectors,values] = eig((matrix+matrix')/2,'vector');
corrected = (vectors.*max(values',floorValue))*vectors';
corrected = (corrected+corrected')/2;
end

function result = model_metrics(models,config,level)
n = config.hours;
rules = integration_rules(config,level);
periodModel = repelem(1:numel(models),cellfun(@(m) numel(m.periods),models));
for index = 1:numel(models)
    models{index} = prepare_scales(models{index},rules.scaleOrder);
end
p = zeros(1,n);
joint = zeros(n);
rampP = zeros(1,n-1);
rampQ = zeros(1,n-1);
allQueries = cell(n,1);
for t = 1:n
    allQueries{t} = select_periods(models{periodModel(t)},t);
    p(t) = voltage_probability(allQueries{t},config,rules);
end
for a = 1:n-1
    for b = a+1:n
        if periodModel(a)==periodModel(b)
            query = select_periods(models{periodModel(a)},[a,b]);
            joint(a,b) = voltage_probability(query,config,rules);
        else
            joint(a,b) = p(a)*p(b);
            if b==a+1
                query = independent_query(allQueries{a},allQueries{b});
            end
        end
        if b==a+1
            [rampP(a),rampQ(a)] = ramp_metrics(query,config,rules);
        end
    end
end
joint = joint+joint'+diag(p);
lower = max(p+p'-1,0);
upper = min(p,p');
departure = max([0; lower(:)-joint(:); joint(:)-upper(:)]);
assert(departure < config.probabilityTolerance, 'A joint probability violates the Frechet bounds.');
assert(all(p>=0 & p<=1) && all(rampP>=0 & rampP<=1),'An event probability lies outside [0,1].');
variance = config.stepHours^2*sum(joint-p'*p,"all");
assert(isfinite(variance) && variance>=0, ...
    'Invalid duration variance %g. Joint range [%g, %g], invalid entries %d.', ...
    variance,min(joint,[],'all'),max(joint,[],'all'),nnz(~isfinite(joint)));
result = struct('p',p,'joint',joint,'durationMean',config.stepHours*sum(p), ...
    'durationVariance',variance,'rampP',rampP,'rampQ',rampQ,'frechetDeparture',departure);
end

function rules = integration_rules(config,level)
normalOrder = config.normalOrders(level);
off = sqrt(1:normalOrder-1);
[V,L] = eig(diag(off,1)+diag(off,-1),'vector');
w = V(1,:)'.^2;
[x,y] = ndgrid(L,L);
rules.normalNodes = L;
rules.normalWeights = w;
rules.jointNodes = [x(:),y(:)];
rules.jointWeights = reshape(w*w',[],1);
[rules.angleNodes,rules.angleWeights] = legendre_rule(config.correlationOrder,1);
[rules.frequencies,rules.frequencyWeights] = legendre_rule( ...
    config.rampFrequencyOrders(level),config.rampFrequencyCaps(level));
rules.scaleOrder = config.scaleOrders(level);
end

function [points,weights] = legendre_rule(order,upper)
indices = 1:order-1;
off = indices./sqrt(4*indices.^2-1);
[vectors,values] = eig(diag(off,1)+diag(off,-1),'vector');
points = upper*(1+values)/2;
weights = upper*vectors(1,:)'.^2;
end

function [roots,weights] = scale_rule(degrees,order)
if isinf(degrees)
    roots = 1;
    weights = 1;
    return
end
index = 1:order-1;
shape = degrees/2;
off = sqrt(index.*(index+shape-1));
jacobi = diag(shape+2*(0:order-1))+diag(off,1)+diag(off,-1);
[vectors,omega] = eig(jacobi,'vector');
roots = sqrt((shape-1)./omega);
weights = vectors(1,:)'.^2;
end

function model = prepare_scales(model,order)
for block = 1:numel(model.nu)
    if isfield(model,'scaleGenerator')
        [model.scaleRoots{block},model.scaleWeights{block}] = model.scaleGenerator(block,block,order);
    else
        [model.scaleRoots{block},model.scaleWeights{block}] = scale_rule(model.nu(block),order);
    end
end
if isfield(model,'scaleGenerator')
    for first = 1:numel(model.nu)
        for second = first+1:numel(model.nu)
            [r,w] = model.scaleGenerator(first,second,order);
            model.pairScales{first,second} = {r,w};
            model.pairScales{second,first} = {r(:,[2,1]),w};
        end
    end
end
end

function query = select_periods(model,periods,localColumns)
if nargin<3
    localColumns = 1:model.width;
end
[found,position] = ismember(periods,model.periods);
assert(all(found),'The requested periods are outside the fitted model.');
indices = voltage_columns(position,model.width,localColumns);
query.weights = model.weights;
query.means = model.means(:,indices);
query.scatter = model.scatter(indices,indices,:);
firstGroup = model.groups(position(1));
s = model.scaleRoots{firstGroup};
w = model.scaleWeights{firstGroup};
if isscalar(periods)
    query.roots = s;
elseif model.groups(position(1))==model.groups(position(2))
    query.roots = [s,s];
else
    secondGroup = model.groups(position(2));
    if isfield(model,'pairScales')
        pair = model.pairScales{firstGroup,secondGroup};
        query.roots = pair{1};
        query.scaleWeights = pair{2};
        return
    end
    s2 = model.scaleRoots{secondGroup};
    w2 = model.scaleWeights{secondGroup};
    [left,right] = ndgrid(s,s2);
    query.roots = [left(:),right(:)];
    w = reshape(w*w2',[],1);
end
query.scaleWeights = w;
end

function combined = independent_query(left,right)
[i,j] = ndgrid(1:numel(left.weights),1:numel(right.weights));
combined.weights = reshape(left.weights'*right.weights,1,[]);
combined.means = [left.means(i(:),:),right.means(j(:),:)];
combined.scatter = zeros(4,4,numel(i));
for component = 1:numel(i)
    combined.scatter(:,:,component) = blkdiag(left.scatter(:,:,i(component)),right.scatter(:,:,j(component)));
end
[s1,s2] = ndgrid(left.roots,right.roots);
combined.roots = [s1(:),s2(:)];
combined.scaleWeights = reshape(left.scaleWeights*right.scaleWeights',[],1);
end

function [probability, byScale] = voltage_probability(query,config,rules)
byScale = zeros(1,size(query.roots,1));
if size(query.roots,1)>1100
    probability = 0;
    for first = 1:800:size(query.roots,1)
        ix = first:min(first+799,size(query.roots,1));
        subset = query;
        subset.roots = query.roots(ix,:);
        subset.scaleWeights = query.scaleWeights(ix);
        [part,byScale(ix)] = voltage_probability(subset,config,rules);
        probability = probability+part;
    end
    return
end
% 条件高斯圆盘积分沿虚部积分，并在实部区间计算高斯概率。
periods = size(query.roots,2);
realCoordinates = 1:2:2*periods;
imagCoordinates = 2:2:2*periods;
probability = 0;
for component = 1:numel(query.weights)
    scatter = query.scatter(:,:,component);
    rotation = zeros(2*periods);
    for period = 1:periods
        ix = 2*period-1:2*period;
        [axes,variance] = eig(scatter(ix,ix),'vector');
        [~,order] = sort(variance,'descend');
        localRotation = axes(:,order);
        if query.means(component,ix)*localRotation(:,1) < 0
            localRotation(:,1) = -localRotation(:,1);
        end
        rotation(ix,ix) = localRotation;
    end
    % 圆盘在正交旋转下保持不变。沿电压方差较小的坐标求积。
    scatter = rotation'*scatter*rotation;
    center = query.means(component,:)*rotation;
    froot = chol(scatter(imagCoordinates,imagCoordinates),'lower');
    factor = scatter(realCoordinates,imagCoordinates)/froot';
    conditional = scatter(realCoordinates,realCoordinates)-factor*factor';
    sd = sqrt(diag(conditional))';
    if periods==1
        nodes = rules.normalNodes;
        integrationWeights = rules.normalWeights;
    else
        nodes = rules.jointNodes;
        integrationWeights = rules.jointWeights;
    end
    fDisplacement = nodes*froot';
    eDisplacement = nodes*factor';
    conditionalProbability = cell(1,periods);
    for period = 1:periods
        scale = query.roots(:,period)';
        f = center(imagCoordinates(period))+fDisplacement(:,period).*scale;
        e = center(realCoordinates(period))+eDisplacement(:,period).*scale;
        variation = sd(period)*scale;
        radius = sqrt(max(config.voltageLimit^2-f.^2,0));
        lower = (-radius-e)./variation;
        upper = (radius-e)./variation;
        conditionalProbability{period} = [lower(:),upper(:)];
    end
    first = conditionalProbability{1};
    if periods==1
        probabilityAtNodes = normal_cdf(first(:,2))-normal_cdf(first(:,1));
    else
        second = conditionalProbability{2};
        rho = conditional(1,2)/prod(sd);
        probabilityAtNodes = gaussian_rectangle(first,second,rho,rules);
    end
    conditionalAtScale = integrationWeights'*reshape(probabilityAtNodes,numel(integrationWeights),[]);
    byScale = byScale + query.weights(component)*conditionalAtScale;
    probability = probability + query.weights(component)*(conditionalAtScale*query.scaleWeights);
end
end

function value = gaussian_rectangle(first,second,rho,rules)
base = (normal_cdf(first(:,2))-normal_cdf(first(:,1))) ...
    .*(normal_cdf(second(:,2))-normal_cdf(second(:,1)));
angle = asin(rho);
if abs(angle)<1e-14
    value = base;
    return
end
sine = sin(angle*rules.angleNodes)';
cosineSquared = 1-sine.^2;
u1 = first(:,2);
u2 = second(:,2);
l1 = first(:,1);
l2 = second(:,1);
valid = u1>l1 & u2>l2;
value = zeros(size(base));
u1 = u1(valid);
u2 = u2(valid);
l1 = l1(valid);
l2 = l2(valid);
term = angular_density(u1,u2,sine,cosineSquared)*rules.angleWeights;
finiteLeft = l1>-9;
finiteRight = l2>-9;
term(finiteRight) = term(finiteRight) ...
    -angular_density(u1(finiteRight),l2(finiteRight),sine,cosineSquared)*rules.angleWeights;
term(finiteLeft) = term(finiteLeft) ...
    -angular_density(l1(finiteLeft),u2(finiteLeft),sine,cosineSquared)*rules.angleWeights;
finiteBoth = finiteLeft & finiteRight;
term(finiteBoth) = term(finiteBoth) ...
    +angular_density(l1(finiteBoth),l2(finiteBoth),sine,cosineSquared)*rules.angleWeights;
value(valid) = base(valid)+angle*term/(2*pi);
end

function density = angular_density(a,b,sine,cosineSquared)
density = exp(-0.5*((a-sine.*b).^2./cosineSquared+b.^2));
end

function p = normal_cdf(x)
p = 0.5*erfc(-x/sqrt(2));
end

function [probability,quantileMW] = ramp_metrics(query,config,rules)
y = 1/config.impedance;
gain = config.baseMVA/config.rampFrequencyScale;
qA = diag([real(y),real(y),-real(y),-real(y)])*gain;
qB = [-real(y);-imag(y);real(y);imag(y)]*gain/2;
[probability,quantileMW] = quadratic_ramp(query,config,rules,qA,qB,0);
end

function [probability,quantileMW] = quadratic_ramp(query,config,rules,qA,qB,qC)
% 输入二次仿射系数采用频率归一化后的功率变化量。
frequency = rules.frequencies';
phi = zeros(size(frequency));
retained = query.scaleWeights>1e-15;
roots = repelem(query.roots(retained,:),1,size(query.means,2)/2);
for component = 1:numel(query.weights)
    m = query.means(component,:)';
    scatterRoot = chol(query.scatter(:,:,component),'lower');
    weights = query.weights(component)*query.scaleWeights(retained);
    center = m'*qA*m+2*qB'*m+qC;
    componentPhi = zeros(size(frequency));
    for row = 1:size(roots,1)
        L = roots(row,:)'.*scatterRoot;
        H = L'*qA*L;
        [rotation,eigenvalues] = eig((H+H')/2,'vector');
        linear = rotation'*(L'*(qA*m+qB));
        denominator = 1-2i*eigenvalues.*frequency;
        componentPhi = componentPhi+weights(row)*exp(1i*frequency*center ...
            -0.5*sum(log(denominator),1) ...
            -2*frequency.^2.*sum(linear.^2./denominator,1));
    end
    phi = phi+componentPhi;
end
integrand = phi.*(rules.frequencyWeights'./frequency)/pi;
tail = @(threshold) 0.5+sum(imag(exp(-1i*frequency*threshold/config.rampFrequencyScale).*integrand));
probability = tail(config.rampLimitMW);
target = 1-config.rampQuantile;
bounds = [-2,2]*config.rampFrequencyScale;
for attempt = 1:6
    if tail(bounds(1))>target && tail(bounds(2))<target
        break
    end
    bounds = 1.5*bounds;
end
assert(tail(bounds(1))>target && tail(bounds(2))<target,'Ramp quantile is outside the inversion bracket.');
quantileMW = fzero(@(threshold)tail(threshold)-target,bounds);
end

function output = audit_joint_cf(model,config,result)
% 直接反演两个电压幅值平方的联合特征函数，核对圆盘积分。
[u,w] = legendre_rule(config.cfAuditOrder,config.cfAuditCap);
[x,y] = ndgrid(u,u);
negative = [x(:),-y(:)];
positive = [x(:),y(:)];
U = [u,zeros(size(u));zeros(size(u)),u];
inverseWeights = w./u;
crossWeights = inverseWeights*inverseWeights';
outIndex = 0;
model = prepare_scales(model,config.scaleOrders(end));
for pair = config.cfAuditPairs'
    outIndex = outIndex+1;
    query = select_periods(model,pair');
    one = complex(zeros(size(U,1),1));
    pos = complex(zeros(size(positive,1),1));
    neg = pos;
    retained = find(query.scaleWeights>1e-12);
    for component = 1:numel(query.weights)
        meanPair = reshape(query.means(component,:),2,2);
        baseRoot = chol(query.scatter(:,:,component),'lower');
        for row = retained'
            L = repelem(query.roots(row,:),2)'.*baseRoot;
            weight = query.weights(component)*query.scaleWeights(row);
            one = one + weight*voltage_cf(U,meanPair,L,config);
            pos = pos + weight*voltage_cf(positive,meanPair,L,config);
            neg = neg + weight*voltage_cf(negative,meanPair,L,config);
        end
    end
    cfProbability = 0.25+sum(repmat(inverseWeights,2,1).*imag(one))/(2*pi) ...
        +crossWeights(:)'*real(neg-pos)/(2*pi^2);
    direct = result.joint(pair(1),pair(2));
    output(outIndex) = struct('pair',pair','cfProbability',cfProbability, ...
        'circleProbability',direct,'absoluteDifference',abs(cfProbability-direct)); %#ok<AGROW>
end
end

function phi = voltage_cf(frequencies,meanPair,L,config)
n = size(frequencies,1);
d = size(L,2);
H1 = L(1:2,:)'*L(1:2,:)/config.voltageFrequencyScale;
H2 = L(3:4,:)'*L(3:4,:)/config.voltageFrequencyScale;
v1 = L(1:2,:)'*meanPair(:,1)/config.voltageFrequencyScale;
v2 = L(3:4,:)'*meanPair(:,2)/config.voltageFrequencyScale;
center = (config.voltageLimit^2-sum(meanPair.^2,1))/config.voltageFrequencyScale;
matrix = complex(zeros(n,d,d));
rhs = -(frequencies(:,1).*v1'+frequencies(:,2).*v2');
for a = 1:d
    for b = a:d
        values = 2i*(frequencies(:,1)*H1(a,b)+frequencies(:,2)*H2(a,b));
        matrix(:,a,b) = values+(a==b);
        matrix(:,b,a) = matrix(:,a,b);
    end
end
logDet = zeros(n,1);
quadratic = zeros(n,1);
% 对称消元中的各主元实部为正，逐项复对数保持平方根分支连续。
for a = 1:d
    pivot = matrix(:,a,a);
    logDet = logDet+log(pivot);
    quadratic = quadratic+rhs(:,a).^2./pivot;
    for b = a+1:d
        rhs(:,b) = rhs(:,b)-matrix(:,b,a).*rhs(:,a)./pivot;
        for c = b:d
            matrix(:,b,c) = matrix(:,b,c)-matrix(:,b,a).*matrix(:,a,c)./pivot;
            matrix(:,c,b) = matrix(:,b,c);
        end
    end
end
phi = exp(1i*(frequencies*center')-0.5*logDet-2*quadratic);
end

function row = summarize(result,reference,method,mode,config)
pError = abs(result.p-reference.p);
adjacent = diag(result.joint,1);
adjacentError = abs(adjacent-diag(reference.joint,1));
stable = config.phase==1;
peak = config.phase==3;
inter = diff(config.phase)~=0;
row = table(mode,method,mean(result.p(stable)),mean(pError(stable)), ...
    mean(result.p(peak)),mean(pError(peak)),mean(adjacent(~inter)), ...
    mean(adjacentError(~inter)),mean(adjacent(inter)),mean(adjacentError(inter)), ...
    result.durationMean,result.durationMean-reference.durationMean, ...
    result.durationVariance,result.durationVariance-reference.durationVariance, ...
    mean(abs(result.rampQ-reference.rampQ)),mean(abs(result.rampP-reference.rampP)), ...
    mean(abs(result.rampQ(inter)-reference.rampQ(inter))), ...
    mean(abs(result.rampP(inter)-reference.rampP(inter))),result.fitSeconds,result.inverseSeconds, ...
    VariableNames=["Mode","Method","QuietProbability","QuietMAE","PeakProbability","PeakMAE", ...
    "WithinJoint","WithinJointMAE","BetweenJoint","BetweenJointMAE","DurationMeanH","DurationMeanErrorH", ...
    "DurationVarianceH2","DurationVarianceErrorH2","RampQ99MAEMW","RampProbabilityMAE", ...
    "BetweenRampQ99MAEMW","BetweenRampProbabilityMAE","FitSeconds","InverseSeconds"]);
end

function output = detailed_metrics(result,reference,method,mode,config)
n = config.hours;
[a,b] = find(triu(true(n),1));
pairIndex = sub2ind([n,n],a,b);
rampPeriod = (1:n-1)';
metric = [repmat("low_voltage",n,1);repmat("joint_low_voltage",numel(a),1); ...
    repmat("ramp_q99_mw",n-1,1);repmat("ramp_exceedance",n-1,1)];
first = [(1:n)';a;rampPeriod;rampPeriod];
second = [(1:n)';b;rampPeriod+1;rampPeriod+1];
estimate = [result.p';result.joint(pairIndex);result.rampQ';result.rampP'];
truth = [reference.p';reference.joint(pairIndex);reference.rampQ';reference.rampP'];
startPhase = config.phase(first)';
endPhase = config.phase(second)';
output = table(repmat(mode,numel(metric),1),repmat(method,numel(metric),1),metric,first,second, ...
    startPhase,endPhase,estimate,truth,estimate-truth, ...
    VariableNames=["Mode","Method","Metric","FirstHour","SecondHour","FirstPhase","SecondPhase", ...
    "Estimate","Reference","SignedError"]);
end
