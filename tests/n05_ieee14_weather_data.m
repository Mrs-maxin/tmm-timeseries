function [data, config] = n05_ieee14_weather_data(profile)
% 生成 IEEE 14 节点天气轨迹，分别计算二阶映射和完整交流潮流参照。
arguments
    profile (1,1) string {mustBeMember(profile,["full","smoke","reuse"])} = "full"
end

testsDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testsDir);
config.matpowerRoot = string(getenv("TMM_MATPOWER_ROOT"));
if strlength(config.matpowerRoot)==0
    config.matpowerRoot = string(fullfile(projectRoot,'cache','matpower-8.1'));
end
if isempty(which('runpf'))
    assert(isfile(fullfile(config.matpowerRoot,'install_matpower.m')), ...
        'Set TMM_MATPOWER_ROOT to MATPOWER 8.1 or install it in cache/matpower-8.1.');
    addpath(config.matpowerRoot);
    evalc('install_matpower(1,0,0)');
end
assert(~isempty(which('case14')) && ~isempty(which('makeYbus')), ...
    'MATPOWER case14 or network admittance functions are missing from the MATLAB path.');

config.hours = 12;
config.stepHours = 1;
config.phase = repelem(1:3,4);
config.trainCount = 1100;
config.referenceCount = 5000;
config.mapCheckCount = 350;
config.trainSeed = 81931;
config.referenceSeed = 51973;
config.scaleNu = [44 9 4.8];
config.dataScaleCorrelation = [1 .35 .20;.35 1 .58;.20 .58 1];
config.nominalLoad = [1 .99 1.01 1.02 1.05 1.10 1.17 1.22 1.28 1.29 1.25 1.20];
config.nominalWind = [17 17 19 18 17 14 11 8 7 8 10 12];
config.anchorLoadFactors = [.86 1 1.14];
config.activeBus = [4 5 9 10 13 14];
config.windBus = [4 9 14];
config.windShare = [.45;.35;.20];
config.featureBuses = [9 13 14];
config.monitoredBus = 14;
config.monitoredBranch = [9 14];
config.interface = [9 14;13 14];
config.voltageLimit = 1.005;
config.branchLimitMW = 12.5;
config.interfaceRampLimitMW = 3.8;
config.slackRampLimitMW = 18;
config.rampQuantile = .99;
config.pfTolerance = 1e-10;
config.mapTolerance = 2e-4;
config.mapGuardMvar = .05;
config.mapVoltageGuard = 1e-5;
config.minMapRcond = 1e-7;
config.matpowerVersion = mpver('all');
config.matpowerSource = which('runpf');
config.outputDir = fullfile(testsDir,'block_tmm_weather');
config.archive = fullfile(config.outputDir,'n05_ieee14_inputs.mat');
if profile=="smoke"
    config.trainCount = 140;
    config.referenceCount = 300;
    config.mapCheckCount = 60;
elseif profile=="reuse"
    assert(isfile(config.archive),'Run the full IEEE 14 data generation before using reuse.');
    saved = load(config.archive,'data','config');
    data = saved.data;
    config = saved.config;
    return
end

network = build_network(config);
[planP,planQ,trainP,trainQ] = weather_inputs(network,config,config.trainSeed,config.trainCount);
[~,~,refP,refQ] = weather_inputs(network,config,config.referenceSeed,config.referenceCount);
fprintf('IEEE 14 节点计算日前计划和二阶电压映射代表点。\n');
timer = tic;
[anchors,planVoltage] = make_anchors(network,planP,planQ,config);
anchorSeconds = toc(timer);
fprintf('IEEE 14 节点计算 %d 条训练轨迹的二阶电压映射。\n',config.trainCount);
timer = tic;
[trainV,trainMask,trainInfo] = mapped_paths(trainP,trainQ,anchors,network,config);
trainSeconds = toc(timer);
fprintf('IEEE 14 节点调用 MATPOWER 求解 %d 条参照轨迹。\n',config.referenceCount);
timer = tic;
[refV,refMask,refInfo] = exact_paths(refP,refQ,network,config);
referenceSeconds = toc(timer);
nCheck = config.mapCheckCount;
fprintf('IEEE 14 节点用配对轨迹核对局部电压映射。\n');
timer = tic;
[mapV,mapMask,mapInfo] = mapped_paths(refP(:,1:nCheck,:),refQ(:,1:nCheck,:),anchors,network,config);
mapCheckSeconds = toc(timer);

delta = mapV-refV(:,1:nCheck,:);
referenceMask = refMask(:,1:nCheck,:);
target = pack_features(refV(:,1:nCheck,:),network);
mapped = pack_features(mapV,network);
data.mapCheck = struct( ...
    'rmseCoordinatesPU',sqrt(mean([real(delta(:));imag(delta(:))].^2)), ...
    'maxVoltageMagnitudeErrorPU',max(abs(abs(mapV)-abs(refV(:,1:nCheck,:))),[],'all'), ...
    'maxTargetCoordinateError',max(abs(mapped-target),[],'all'), ...
    'qStateDisagreements',nnz(mapMask~=referenceMask), ...
    'qStateChecks',numel(referenceMask), ...
    'mapOnlySeconds',mapCheckSeconds,'details',mapInfo);
data.train = pack_features(trainV,network);
data.reference = pack_features(refV,network);
data.plan = pack_features(planVoltage,network);
data.network = rmfield(network,{'Ybus','mpc','options'});
data.anchorSeconds = anchorSeconds;
data.trainSeconds = trainSeconds;
data.referenceSeconds = referenceSeconds;
data.trainInfo = trainInfo;
data.trainLimitedStateCount = nnz(trainMask);
data.referenceInfo = refInfo;
data.refLimitedStateCount = nnz(refMask);
data.nominalLimitedStateCount = sum(arrayfun(@(anchor)nnz(anchor.limited),anchors(:,2)));
data.matlabVersion = version;
fprintf('IEEE 14 节点参照耗时 %.3f 秒。训练回退 %d 次，参照限幅 %d 个节点时段。\n', ...
    referenceSeconds,trainInfo.fallbackCount,data.refLimitedStateCount);
if profile=="full"
    save(config.archive,'data','config');
end
end

function network = build_network(config)
define_constants;
mpc = loadcase('case14');
slack = find(mpc.bus(:,BUS_TYPE)==REF);
assert(isscalar(slack) && all(mpc.bus(:,BUS_I)==(1:size(mpc.bus,1))'),'case14 bus numbering or slack differs.');
mpc.gen(mpc.gen(:,GEN_BUS)==slack,[QMIN QMAX]) = [-1e4 1e4];
[Ybus,Yf] = makeYbus(mpc);
gBus = mpc.gen(:,GEN_BUS);
pv = find(mpc.bus(:,BUS_TYPE)==PV);
qLimits = zeros(size(mpc.bus,1),2);
pSchedule = zeros(size(mpc.bus,1),1);
pSchedule(gBus) = mpc.gen(:,PG);
qLimits(gBus,:) = mpc.gen(:,[QMIN QMAX]);
voltageSet = mpc.bus(:,VM);
voltageSet(gBus) = mpc.gen(:,VG);
[found,rows] = ismember(config.interface,mpc.branch(:,[F_BUS T_BUS]),'rows');
[foundBranch,monitoredRow] = ismember(config.monitoredBranch,mpc.branch(:,[F_BUS T_BUS]),'rows');
assert(all(found) && foundBranch,'The selected branches must use the MATPOWER from-end orientation.');
options = mpoption('verbose',0,'out.all',0,'pf.alg','NR','pf.tol',config.pfTolerance, ...
    'pf.enforce_q_lims',1,'exp.use_legacy_core',1);
network = struct('mpc',mpc,'baseMVA',mpc.baseMVA,'Ybus',full(Ybus),'slack',slack, ...
    'pv',pv,'generatorBuses',gBus,'pSchedule',pSchedule,'qLimits',qLimits, ...
    'voltageSet',voltageSet,'featureBuses',config.featureBuses,'monitoredBus',config.monitoredBus, ...
    'branches',config.interface,'branchSelf',full(Yf(sub2ind(size(Yf),rows,config.interface(:,1)))), ...
    'branchRemote',full(Yf(sub2ind(size(Yf),rows,config.interface(:,2)))), ...
    'monitoredBranchIndex',find(rows==monitoredRow),'options',options);
end

function [pBase,qBase,p,q] = weather_inputs(network,config,seed,count)
define_constants;
rng(seed,'twister');
busCount = size(network.mpc.bus,1);
hours = config.hours;
offset = network.mpc.bus(:,PD);
reactive = network.mpc.bus(:,QD);
pBase = offset.*config.nominalLoad;
qBase = reactive.*config.nominalLoad;
pBase(config.windBus,:) = pBase(config.windBus,:)-config.windShare.*config.nominalWind;
p = repmat(reshape(pBase,busCount,1,hours),1,count,1);
q = repmat(reshape(qBase,busCount,1,hours),1,count,1);
severity = rand(count,1)<.28;
timeRoot = chol(toeplitz(.70.^(0:hours-1)));
z = randn(count,3)*chol(config.dataScaleCorrelation);
scales = zeros(count,3);
for b = 1:3
    alpha = config.scaleNu(b)/2;
    scales(:,b) = sqrt((alpha-1)./gammaincinv(0.5*erfc(z(:,b)/sqrt(2)),alpha));
end
spread = scales(:,config.phase).*(.90+.30*severity);
common = randn(count,hours)*timeRoot;
wind = randn(count,hours)*timeRoot;
amplitude = [.035 .035 .040 .045 .050 .062 .070 .082 .095 .098 .093 .080];
severeLoad = [.008 .009 .012 .016 .025 .033 .041 .055 .065 .069 .061 .046];
for bus = 1:busCount
    local = randn(count,hours)*timeRoot;
    weight = .28;
    if ismember(bus,config.activeBus)
        weight = .57;
    end
    perturbation = spread.*amplitude.*(weight*common+sqrt(1-weight^2)*local);
    loadShock = .26*tanh((severity.*severeLoad+perturbation)/.26);
    p(bus,:,:) = p(bus,:,:)+reshape(offset(bus)*loadShock,1,count,hours);
    qLocal = randn(count,hours)*timeRoot;
    qShock = reactive(bus)*(1.15*loadShock+.035*spread.*qLocal);
    q(bus,:,:) = q(bus,:,:)+reshape(11*tanh(qShock/11),1,count,hours);
end
for index = 1:numel(config.windBus)
    bus = config.windBus(index);
    weatherAmplitude = [3 3 3.2 3.5 4.1 5.0 5.5 6.0 6.4 7.0 6.4 5.4];
    variation = 13*tanh((wind.*spread.*weatherAmplitude+2.3*severity)/13);
    p(bus,:,:) = p(bus,:,:)+reshape(config.windShare(index)*variation,1,count,hours);
end
end

function [anchors, nominal] = make_anchors(network,pBase,qBase,config)
define_constants;
count = size(pBase,2);
nominal = complex(zeros(size(pBase,1),1,count));
for t = 1:count
    for index = 1:numel(config.anchorLoadFactors)
        factor = config.anchorLoadFactors(index);
        [voltage,limited,result] = solve_matpower(network,factor*pBase(:,t),factor*qBase(:,t));
        if factor==1
            nominal(:,1,t) = voltage;
        end
        normalPV = network.pv(limited(network.pv)==0);
        nonSlack = setdiff((1:numel(voltage))',network.slack);
        pq = setdiff(nonSlack,normalPV);
        qFix = zeros(size(voltage));
        qFix(network.generatorBuses) = result.gen(:,QG);
        subset = struct('voltage',voltage,'limited',limited,'normalPV',normalPV, ...
            'nonSlack',nonSlack,'pq',pq,'qFix',qFix,'factorization',[]);
        v = voltage;
        Y = network.Ybus;
        injectionCurrent = Y*v;
        dP = diag(conj(injectionCurrent))+diag(v)*conj(Y);
        dQ = 1i*diag(conj(injectionCurrent))-1i*diag(v)*conj(Y);
        derivatives = [dP(:,nonSlack),dQ(:,nonSlack)];
        voltageDerivative = [2*diag(real(v)),2*diag(imag(v))];
        jacobian = [real(derivatives(nonSlack,:));imag(derivatives(pq,:)); ...
            voltageDerivative(normalPV,[nonSlack;nonSlack+numel(v)])];
        if rcond(jacobian)>config.minMapRcond
            subset.factorization = decomposition(jacobian,'lu');
        end
        subset.rhs = ac_equations(v,subset,network);
        anchors(t,index) = subset; %#ok<AGROW>
    end
end
end

function value = ac_equations(voltage,anchor,network)
power = voltage.*conj(network.Ybus*voltage);
value = [real(power(anchor.nonSlack,:));imag(power(anchor.pq,:));abs(voltage(anchor.normalPV,:)).^2];
end

function [voltage,limited,diagnostics] = mapped_paths(p,q,anchors,network,config)
[busCount,count,hours] = size(p);
voltage = complex(zeros(busCount,count,hours));
limited = zeros(busCount,count,hours,'int8');
diagnostics = struct('fallbackCount',0,'attempts',count*hours, ...
    'acceptedAlternativeAnchorCount',0,'maxAcceptedResidualPU',0);
for t = 1:hours
    best = Inf(1,count);
    acceptedIndex = zeros(1,count);
    for index = 1:size(anchors,2)
        anchor = anchors(t,index);
        if isempty(anchor.factorization)
            continue
        end
        rhs = [(network.pSchedule(anchor.nonSlack)-p(anchor.nonSlack,:,t))/network.baseMVA; ...
            (anchor.qFix(anchor.pq)-q(anchor.pq,:,t))/network.baseMVA; ...
            repmat(network.voltageSet(anchor.normalPV).^2,1,count)];
        difference = rhs-anchor.rhs;
        distance = sum(difference.^2,1);
        chosen = find(distance<best);
        if isempty(chosen)
            continue
        end
        first = anchor.factorization\difference(:,chosen);
        delta = complex(zeros(busCount,numel(chosen)));
        n = numel(anchor.nonSlack);
        delta(anchor.nonSlack,:) = complex(first(1:n,:),first(n+1:end,:));
        second = -(anchor.factorization\ac_equations(delta,anchor,network));
        v = anchor.voltage+delta;
        v(anchor.nonSlack,:) = v(anchor.nonSlack,:)+complex(second(1:n,:),second(n+1:end,:));

        discrepancy = max(abs(ac_equations(v,anchor,network)-rhs(:,chosen)),[],1);
        qg = imag(v.*conj(network.Ybus*v))*network.baseMVA+q(:,chosen,t);
        pv = anchor.normalPV;
        upper = find(anchor.limited==1);
        lower = find(anchor.limited==-1);
        valid = discrepancy<=config.mapTolerance ...
            & all(qg(pv,:)>network.qLimits(pv,1)+config.mapGuardMvar ...
            & qg(pv,:)<network.qLimits(pv,2)-config.mapGuardMvar,1) ...
            & all(abs(v(upper,:)).^2<=network.voltageSet(upper).^2-config.mapVoltageGuard,1) ...
            & all(abs(v(lower,:)).^2>=network.voltageSet(lower).^2+config.mapVoltageGuard,1);
        accepted = chosen(valid);
        if ~isempty(accepted)
            voltage(:,accepted,t) = v(:,valid);
            limited(:,accepted,t) = repmat(anchor.limited,1,sum(valid));
            acceptedIndex(accepted) = index;
            best(accepted) = distance(accepted);
            diagnostics.maxAcceptedResidualPU = max(diagnostics.maxAcceptedResidualPU,max(discrepancy(valid)));
        end
    end
    for sample = find(acceptedIndex==0)
        [voltage(:,sample,t),limited(:,sample,t)] = solve_matpower(network,p(:,sample,t),q(:,sample,t));
    end
    diagnostics.fallbackCount = diagnostics.fallbackCount+nnz(acceptedIndex==0);
    diagnostics.acceptedAlternativeAnchorCount = diagnostics.acceptedAlternativeAnchorCount+ ...
        nnz(acceptedIndex>0 & acceptedIndex~=find(config.anchorLoadFactors==1));
end
end

function [voltage,limited,diagnostics] = exact_paths(p,q,network,config)
[busCount,count,hours] = size(p);
voltage = complex(zeros(busCount,count,hours));
limited = zeros(busCount,count,hours,'int8');
maxMismatch = 0;
for t = 1:hours
    fprintf('MATPOWER 完整交流潮流时段 %d/%d，轨迹数 %d。\n',t,hours,count);
    for sample = 1:count
        [v,mask,result] = solve_matpower(network,p(:,sample,t),q(:,sample,t));
        voltage(:,sample,t) = v;
        limited(:,sample,t) = mask;
        if mod(sample,25)==1
            mismatch = ac_mismatch(result,v,network,p(:,sample,t),q(:,sample,t));
            maxMismatch = max(maxMismatch,mismatch);
        end
    end
end
assert(maxMismatch<5*config.pfTolerance,'The sampled MATPOWER nodal balance residual is excessive.');
diagnostics = struct('attempts',count*hours,'converged',count*hours,'sampledMaxMismatchPU',maxMismatch);
end

function [v,limited,result] = solve_matpower(network,p,q)
define_constants;
caseData = network.mpc;
caseData.bus(:,[PD QD]) = [p(:),q(:)];
[result,success] = runpf(caseData,network.options);
assert(success, 'MATPOWER AC power flow failed for an IEEE 14 weather state.');
assert(isequal(find(result.bus(:,BUS_TYPE)==REF),network.slack), ...
    'MATPOWER changed the designated slack bus.');
v = result.bus(:,VM).*exp(1i*deg2rad(result.bus(:,VA)));
limited = zeros(size(v),'int8');
for bus = network.pv'
    if result.bus(bus,BUS_TYPE)==PQ
        qGen = result.gen(network.generatorBuses==bus,QG);
        [errorAtBound,bound] = min(abs(qGen-network.qLimits(bus,:)));
        assert(errorAtBound<1e-6,'A converted PV bus is away from its reactive limit.');
        limited(bus) = int8(2*bound-3);
    end
end
end

function mismatch = ac_mismatch(result,v,network,p,q)
define_constants;
generation = complex(zeros(size(v)));
generation(network.generatorBuses) = result.gen(:,PG)+1i*result.gen(:,QG);
specified = (generation-(p+1i*q))/network.baseMVA;
mismatch = max(abs(v.*conj(network.Ybus*v)-specified));
end

function output = pack_features(voltage,network)
[~,count,hours] = size(voltage);
busCount = numel(network.featureBuses);
width = 2*busCount+1;
output = zeros(count,hours*width);
for t = 1:hours
    v = voltage(:,:,t);
    selected = v(network.featureBuses,:);
    ix = (t-1)*width+(1:width);
    output(:,ix(1:2:2*busCount)) = real(selected)';
    output(:,ix(2:2:2*busCount)) = imag(selected)';
    output(:,ix(end)) = network.baseMVA*real(v(network.slack,:).*conj(network.Ybus(network.slack,:)*v))';
end
end
