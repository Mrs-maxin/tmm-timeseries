function report = run_stage1_case2bus()
% 核验两节点入口，并在独立天气过程上比较分量独立自由度 TMM 与 GMM。
testDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testDir);
addpath(projectRoot);
output = fullfile(testDir,'stage01');
if ~isfolder(output)
    mkdir(output);
end
timer = tic;
caseRun = TMMTimeseries_case2bus();
entrySeconds = toc(timer);
projectCheck = verify_entry(caseRun,projectRoot,entrySeconds);
tools = run_block_tmm_weather("tools");
api = stage01_qaf_inversion();
config = tools.config;
config.impedance = projectCheck.impedanceReal+1i*projectCheck.impedanceImag;
config.baseMVA = projectCheck.baseMVA;
config.voltageLimit = projectCheck.voltageLimit;
config.rampLimitMW = .15*config.baseMVA;
config.rampFrequencyScale = .10*config.baseMVA;
config.trainCount = 6000;
config.referenceCount = 200000;
config.emIterations = 800;
config.emTolerance = 2e-7;
config.nuBounds = [4.25,100];
config.normalOrders = [14,20];
config.correlationOrder = 18;
config.rampFrequencyOrders = [144,222];
config.rampFrequencyCaps = [42,64];
numerics = api.settings();
numerics.scaleAbs = 1e-9;
numerics.scaleRel = 1e-7;
summaryRows = table();
detailRows = table();
report = struct('projectCase',projectCheck,'matlab',version,'architecture',computer);
for mode = config.modes
    fprintf('Stage 1 计算 %s 的训练与独立交流潮流参照。\n',mode);
    timer = tic;
    [training,~,trainResidual] = tools.acWeather(config,mode,config.trainSeed,config.trainCount);
    trainingACSeconds = toc(timer);
    timer = tic;
    [referenceVoltage,referencePower,refResidual] = tools.acWeather(config,mode,config.referenceSeed,config.referenceCount);
    reference = tools.empirical(referenceVoltage,referencePower,config);
    reference.inverseSeconds = toc(timer);
    reference.fitSeconds = 0;
    assert(max(trainResidual,refResidual)<config.acTolerance,'Synthetic high-voltage AC residual exceeds tolerance.');
    timer = tic;
    [gaussian,gmmFit] = tools.fit(training,1:config.hours,ones(1,config.hours),true,config);
    gmmSeconds = toc(timer);
    timer = tic;
    [student,tFit] = fit_independent_nu(training,gaussian,config,tools);
    tSeconds = toc(timer);
    assert(gmmFit.converged && tFit.converged,'A Stage 1 fit reached the iteration limit.');
    precisions = cell(1,2);
    summaryRows = [summaryRows;tools.summary(reference,reference,"AC",mode,config)]; %#ok<AGROW>
    detailRows = [detailRows;tools.detail(reference,reference,"AC",mode,config)]; %#ok<AGROW>
    for k = 1:2
        modelSpec = {gaussian,student};
        methodNames = ["GMM","TMM_independent_nu"];
        trainTimes = [gmmSeconds,tSeconds+gmmSeconds];
        name = methodNames(k);
        fprintf('Stage 1 计算 %s 的全部时段对和爬坡分位。\n',name);
        timer = tic;
        coarse = fitted_metrics(modelSpec{k},config,tools,api,numerics,1);
        coarseSeconds = toc(timer);
        timer = tic;
        result = fitted_metrics(modelSpec{k},config,tools,api,numerics,2);
        result.inverseSeconds = toc(timer);
        result.fitSeconds = trainTimes(k);
        differences = tools.compare(result,coarse);
        assert(all(differences<=config.cfTolerance), ...
            'Stage 1 indicator changes exceed the refinement tolerance.');
        summaryRows = [summaryRows;tools.summary(result,reference,name,mode,config)]; %#ok<AGROW>
        detailRows = [detailRows;tools.detail(result,reference,name,mode,config)]; %#ok<AGROW>
        precisions{k} = struct('method',name,'coarseSeconds',coarseSeconds, ...
            'fineSeconds',result.inverseSeconds,'maximumDifferences',differences, ...
            'frechetDeparture',result.frechetDeparture, ...
            'negativeTailDeparture',result.negativeTailDeparture, ...
            'stageBoundaryJoint',[result.joint(4,5),result.joint(8,9)], ...
            'durationMeanHours',result.durationMean,'durationVarianceHours2',result.durationVariance);
    end
    report.(mode) = struct('trainAcSeconds',trainingACSeconds,'referenceSeconds',reference.inverseSeconds, ...
        'maxTrainingResidualPU',trainResidual,'maxReferenceResidualPU',refResidual, ...
        'gmmFit',gmmFit,'tmmFit',tFit,'quadrature',[precisions{:}], ...
        'referenceProbabilitySE',reference.pSE,'referenceJointSE',reference.jointSE, ...
        'referenceDurationVarianceSE',reference.durationVarianceSE, ...
        'referenceRampQuantileCI',reference.rampQCI);
end
disp(summaryRows);
report.config = rmfield(config,{'impedance','outputDir'});
report.integrationOptions = numerics;
writetable(summaryRows,fullfile(output,'stage1_summary.csv'));
writetable(detailRows,fullfile(output,'stage1_detail.csv'));
writelines(string(jsonencode(report,PrettyPrint=true)),fullfile(output,'stage1_run.json'));
end

function check = verify_entry(run,projectRoot,seconds)
manifest = jsondecode(fileread(run.manifestFile));
paths = string(manifest.outputs.files);
assert(numel(paths)==4 && all(isfile(paths)),'The case output manifest is incomplete.');
[~,name,ext] = fileparts(paths);
assert(isequal(sort(name+ext),sort(["period_voltages.csv";"paired_voltages.csv";"summary.txt";"run_manifest.json"])), ...
    'Unexpected case outputs in run_manifest.json.');
sourcePath = fullfile(projectRoot,'data','case2bus','source_load.csv');
source = readtable(sourcePath,TextType="string");
period = readtable(fullfile(run.resultDir,'period_voltages.csv'),TextType="string");
paired = readtable(fullfile(run.resultDir,'paired_voltages.csv'),TextType="string");
source = sortrows(source,{'trajectoryId','period'});
period = sortrows(period,{'trajectoryId','period'});
assert(isequal(source.trajectoryId,period.trajectoryId) && isequal(source.period,period.period), ...
    'The exported AC time keys differ from the source trajectories.');
cfg = manifest.config;
P = source.windMW+source.solarMW-source.loadMW;
Q = source.windMVAr+source.solarMVAr-source.loadMVAr;
netErrors = [max(abs(P-period.pNetMW)),max(abs(Q-period.qNetMVAr))];
assert(max(netErrors)<cfg.powerResidualTolerancePu,'Exported net injections differ from the source balances.');
Z = cfg.lineResistancePu+1i*cfg.lineReactancePu;
target = (P+1i*Q)/cfg.baseMVA;
value = conj(Z)*target;
f = -imag(value);
v = (1+sqrt(1+4*(real(value)-f.^2)))/2+1i*f;
exported = period.voltageRealPu+1i*period.voltageImagPu;
residual = max(abs(exported.*conj((exported-1)/Z)-target));
dV = max(abs(exported-v));
assert(residual<cfg.powerResidualTolerancePu && dV<cfg.powerResidualTolerancePu ...
    && all(real(exported)>.5),'The exported phasors do not satisfy the high-voltage AC branch.');
assert(isequal(logical(period.lowVoltage),abs(exported)<cfg.voltageMinPu), ...
    'The low-voltage flags disagree with the AC voltages.');
first = period(period.period==1,:);
second = period(period.period==2,:);
paired = sortrows(paired,'trajectoryId');
assert(isequal(paired.trajectoryId,first.trajectoryId,second.trajectoryId) ...
    && isequal([paired.voltageReal1Pu,paired.voltageImag1Pu,paired.voltageReal2Pu,paired.voltageImag2Pu], ...
    [first.voltageRealPu,first.voltageImagPu,second.voltageRealPu,second.voltageImagPu]) ...
    && isequal([paired.low1,paired.low2],[first.lowVoltage,second.lowVoltage]) ...
    && isequal(logical(paired.bothLow),logical(paired.low1 & paired.low2)), ...
    'The paired case outputs disagree with period_voltages.csv.');
assert(paired.bothLow(paired.trajectoryId=="A")==1 && paired.bothLow(paired.trajectoryId=="B")==0, ...
    'The known A and B low-voltage event flags differ.');
data = TMMTimeseries_utils.io.load_case_inputs(cfg);
assert(string(data.dataVersionFingerprint)==string(manifest.inputs.dataVersionFingerprint), ...
    'The input content fingerprint disagrees with the run manifest.');
check = struct('elapsedSeconds',seconds,'files',{cellstr(name+ext)},'maximumNetInjectionErrors',netErrors, ...
    'maximumACResidualRecomputedPU',residual,'maximumPrintedResidualPU',max(period.powerResidualPu), ...
    'maximumHighVoltageBranchDifferencePU',dV,'maxPowerResidualTolerancePU',cfg.powerResidualTolerancePu, ...
    'baseMVA',cfg.baseMVA,'impedanceReal',cfg.lineResistancePu,'impedanceImag',cfg.lineReactancePu, ...
    'voltageLimit',cfg.voltageMinPu,'pairedTrajectories',height(paired),'bothLow',sum(paired.bothLow), ...
    'voltageReal',real(exported),'voltageImag',imag(exported), ...
    'inputFingerprint',manifest.inputs.dataVersionFingerprint,'gitCommit',manifest.git.commit);
end

function [model,record] = fit_independent_nu(data,seed,config,tools)
normalizer = std(data,0,1);
offset = mean(data,1);
X = (data-offset)./normalizer;
[n,d] = size(X);
mu = (seed.means-offset)./normalizer;
weights = seed.weights;
nu = [8,32];
assert(numel(weights)==numel(nu),'The benchmark uses two mixture components.');
S = seed.scatter./(normalizer'*normalizer);
for k = 1:2
    S(:,:,k) = tools.positiveCovariance(S(:,:,k)*(nu(k)-2)/nu(k),config.eigenFloor);
end
likelihood = zeros(1,config.emIterations);
converged = false;
for iteration = 1:config.emIterations
    [score,w] = posterior_density(X,mu,S,nu,weights);
    likelihood(iteration) = score;
    if iteration>1 && abs(score-likelihood(iteration-1)) <= config.emTolerance*(1+abs(score))
        converged = true;
        break
    end
    weights = mean(w,1);
    assert(all(weights>.02),'A Stage 1 mixture component has collapsed.');
    for k = 1:2
        centered = X-mu(k,:);
        radius = sum((centered/chol(S(:,:,k))).^2,2);
        precision = (nu(k)+d)./(nu(k)+radius);
        wt = w(:,k).*precision;
        mu(k,:) = (wt'*X)/sum(wt);
        centered = X-mu(k,:);
        S(:,:,k) = tools.positiveCovariance(centered'*(wt.*centered)/(n*weights(k)),config.eigenFloor);
        radius = sum((centered/chol(S(:,:,k))).^2,2);
        loss = @(v) -(gammaln((v+d)/2)-gammaln(v/2)-d/2*log(v) ...
            -(v+d)/2*(w(:,k)'*log1p(radius/v))/(n*weights(k)));
        candidates = [config.nuBounds,nu(k),fminbnd(loss,config.nuBounds(1),config.nuBounds(2))];
        [~,best] = min(arrayfun(loss,candidates));
        nu(k) = candidates(best);
    end
end
[last,~] = posterior_density(X,mu,S,nu,weights);
minEigen = [min(eig(S(:,:,1))),min(eig(S(:,:,2)))];
record = struct('nu',nu,'weights',weights,'iterations',iteration,'converged',converged, ...
    'minimumStandardizedScatterEigenvalue',minEigen,'initialLikelihood',likelihood(1), ...
    'finalLikelihood',last,'smallestLikelihoodStep',min([0 diff([likelihood(1:iteration),last])]));
assert(record.smallestLikelihoodStep>=-1e-6,'The constrained Stage 1 likelihood materially decreased.');
model = struct('weights',weights,'means',mu.*normalizer+offset,'nu',nu, ...
    'scatter',S.*(normalizer'*normalizer));
end

function [value,w] = posterior_density(X,mu,S,nu,weights)
[n,d] = size(X);
parts = zeros(n,numel(weights));
for k = 1:numel(weights)
    U = chol(S(:,:,k));
    radius = sum(((X-mu(k,:))/U).^2,2);
    v = nu(k);
    parts(:,k) = log(weights(k))+gammaln((v+d)/2)-gammaln(v/2) ...
        -sum(log(diag(U)))-d/2*log(v*pi)-(v+d)/2*log1p(radius/v);
end
peak = max(parts,[],2);
values = exp(parts-peak);
mass = sum(values,2);
value = sum(peak+log(mass));
w = values./mass;
end

function result = fitted_metrics(model,config,tools,api,numeric,level)
n = config.hours;
rules = tools.rules(config,level);
p = zeros(1,n);
pJoint = zeros(n);
rampP = zeros(1,n-1);
rampQ = rampP;
[nodes,weights] = api.legendre(config.rampFrequencyOrders(level),config.rampFrequencyCaps(level));
g = config.baseMVA/config.rampFrequencyScale;
y = 1/config.impedance;
A = real(y)*g*diag([1 1 -1 -1]);
b = g/2*[-real(y);-imag(y);real(y);imag(y)];
nu = model.nu;
if isscalar(nu)
    nu = repmat(nu,1,numel(model.weights));
end
for a = 1:n
    cols = 2*a-1:2*a;
    p(a) = voltage_event(model,nu,cols,config,tools,api,numeric,rules);
    for t = a+1:n
        pair = [cols,2*t-1,2*t];
        pJoint(a,t) = voltage_event(model,nu,pair,config,tools,api,numeric,rules);
        if t==a+1
            phi = complex(zeros(size(nodes)));
            for k = 1:numel(model.weights)
                item = api.component(model.means(k,pair),model.scatter(pair,pair,k),nu(k));
                form = api.compile(item,A,b,0);
                values = arrayfun(@(u) api.scaleAverage(item.nu,@(s)exp(api.logPhi(form,u,s)),numeric),nodes);
                phi = phi+model.weights(k)*values;
            end
            cdfKernel = phi.*weights./nodes/pi;
            survival = @(q) .5+sum(imag(exp(-1i*nodes*q/config.rampFrequencyScale).*cdfKernel));
            rampP(a) = survival(config.rampLimitMW);
            target = 1-config.rampQuantile;
            bracket = [-.5,.5]*config.baseMVA;
            assert(survival(bracket(1))>target && survival(bracket(2))<target,'A fitted ramp quantile is outside the search interval.');
            rampQ(a) = fzero(@(q)survival(q)-target,bracket);
        end
    end
end
pJoint = pJoint+pJoint'+diag(p);
lower = max(p+p'-1,0);
upper = min(p,p');
departure = max([0;lower(:)-pJoint(:);pJoint(:)-upper(:)]);
variance = config.stepHours^2*sum(pJoint-p'*p,'all');
outOfRange = max([0,-rampP,rampP-1]);
assert(departure<1e-4 && variance>=0 && outOfRange<1e-5,'A fitted probability or variance failed its numerical range check.');
result = struct('p',p,'joint',pJoint,'durationMean',config.stepHours*sum(p), ...
    'durationVariance',variance,'rampP',rampP,'rampQ',rampQ, ...
    'frechetDeparture',departure,'negativeTailDeparture',outOfRange);
end

function probability = voltage_event(model,nu,columns,config,tools,api,numeric,rules)
probability = 0;
for k = 1:numel(model.weights)
    query = struct('means',model.means(k,columns),'scatter',model.scatter(columns,columns,k),'weights',1);
    p = api.scaleAverage(nu(k),@(s)circle_at_scales(s,query,config,tools,rules,numel(columns)/2),numeric);
    probability = probability+model.weights(k)*p;
end
end

function values = circle_at_scales(s,query,config,tools,rules,periodCount)
query.roots = repmat(sqrt(s(:)),1,periodCount);
query.scaleWeights = ones(numel(s),1)/numel(s);
[~,byScale] = tools.voltageProbability(query,config,rules);
values = reshape(byScale,size(s));
end
