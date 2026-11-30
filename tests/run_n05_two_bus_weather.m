function twoBus = run_n05_two_bus_weather(profile)
% 复用 N04 输入，计算两种跨阶段尺度关联及两个基准模型。
arguments
    profile (1,1) string {mustBeMember(profile,["full","smoke"])} = "full"
end
tools = run_block_tmm_weather("tools");
config = tools.config;
config.scaleOrders = [14 26];
config.normalOrders = [12 18];
config.rampFrequencyOrders = [180 280];
config.rampFrequencyCaps = [40 56];
if profile=="smoke"
    config.trainCount = 380;
    config.referenceCount = 8000;
    config.emIterations = 45;
    config.scaleOrders = [6 10];
    config.normalOrders = [8 12];
    config.rampFrequencyOrders = [90 140];
    config.rampFrequencyCaps = [29 40];
end
methods = ["TMM","BlockTMM","CopulaBlock","GammaBlock"];
tableRows = table();
detailRows = table();
twoBus = struct();
for mode = config.modes
    fprintf('N05 两节点工况 %s。\n',mode);
    [train,~,trainResidual] = tools.acWeather(config,mode,config.trainSeed,config.trainCount);
    timer = tic;
    [refVoltage,refPower,referenceResidual] = tools.acWeather(config,mode,config.referenceSeed,config.referenceCount);
    empirical = tools.empirical(refVoltage,refPower,config);
    empirical.fitSeconds = 0;
    empirical.inverseSeconds = toc(timer);
    assert(max(trainResidual,referenceResidual)<config.acTolerance, 'N04 reference residual check failed.');
    timer = tic;
    [standard,standardFit] = tools.fit(train,1:config.hours,ones(1,config.hours),false,config);
    standardSeconds = toc(timer);
    timer = tic;
    [block,blockFit] = tools.fit(train,1:config.hours,config.phase,false,config);
    blockSeconds = toc(timer);
    timer = tic;
    [coupled,dependence] = n05_fit_scale_dependence(train,block);
    dependenceSeconds = toc(timer);
    models = [{standard,block},coupled];
    modelResults = struct();
    summary = tools.summary(empirical,empirical,"AC",mode,config);
    detail = tools.detail(empirical,empirical,"AC",mode,config);
    record = struct('coupling',dependence,'standardFit',standardFit,'blockFit',blockFit, ...
        'standardFitSeconds',standardSeconds,'blockFitSeconds',blockSeconds, ...
        'candidatePreparationSecondsTogether',dependenceSeconds, ...
        'trainResidualPU',trainResidual,'referenceResidualPU',referenceResidual);
    for index = 1:numel(methods)
        method = methods(index);
        options = config;
        if method=="CopulaBlock"
            options.scaleOrders = [16 28];
        elseif method=="GammaBlock"
            options.scaleOrders = [10 16];
        end
        if profile=="smoke" && index>=3
            options.scaleOrders = [6 9];
        end
        timer = tic;
        coarse = tools.evaluate(models(index),options,1);
        coarseSeconds = toc(timer);
        timer = tic;
        evaluated = tools.evaluate(models(index),options,2);
        evaluated.inverseSeconds = toc(timer);
        fitTimes = [standardSeconds blockSeconds blockSeconds+dependenceSeconds blockSeconds+dependenceSeconds];
        evaluated.fitSeconds = fitTimes(index);
        summary = [summary;tools.summary(evaluated,empirical,method,mode,config)]; %#ok<AGROW>
        detail = [detail;tools.detail(evaluated,empirical,method,mode,config)]; %#ok<AGROW>
        modelResults.(method) = struct('scaleOrders',options.scaleOrders,'coarseSeconds',coarseSeconds, ...
            'inverseSeconds',evaluated.inverseSeconds,'numericDifference',tools.compare(evaluated,coarse), ...
            'p89',evaluated.joint(8,9),'p89Error',evaluated.joint(8,9)-empirical.joint(8,9), ...
            'rampQ99Boundaries',evaluated.rampQ([4,8]), ...
            'rampQ99BoundaryMAE',mean(abs(evaluated.rampQ([4,8])-empirical.rampQ([4,8]))), ...
            'rampQ99_89',evaluated.rampQ(8),'rampP89',evaluated.rampP(8), ...
            'rampP89Error',evaluated.rampP(8)-empirical.rampP(8));
        fprintf('%s 的第 8 至 9 时段联合误差 %.4f 个百分点，跨阶段爬坡分位误差 %.3f MW，指标耗时 %.3f 秒。\n',...
            method,100*modelResults.(method).p89Error,modelResults.(method).rampQ99BoundaryMAE,evaluated.inverseSeconds);
    end
    record.reference = struct('p89',empirical.joint(8,9),'p89SE',empirical.jointSE(8,9), ...
        'rampQ99Boundaries',empirical.rampQ([4,8]),'rampQ99BoundariesCI',empirical.rampQCI(:,[4,8]), ...
        'rampP89',empirical.rampP(8),'rampP89SE',empirical.rampPSE(8), ...
        'empiricalSeconds',empirical.inverseSeconds);
    record.methods = modelResults;
    twoBus.(mode) = record;
    tableRows = [tableRows;summary]; %#ok<AGROW>
    detailRows = [detailRows;detail]; %#ok<AGROW>
end

candidateNames = methods(3:4);
scores = zeros(1,numel(candidateNames));
for index = 1:numel(candidateNames)
    method = candidateNames(index);
    stage = twoBus.stage_specific.methods;
    shock = twoBus.shared_shock.methods;
    scores(index) = abs(stage.(method).p89Error)/max(abs(stage.BlockTMM.p89Error),1e-6) ...
        +shock.(method).rampQ99BoundaryMAE/max(shock.BlockTMM.rampQ99BoundaryMAE,1e-6);
end
[~,first] = min(scores);
twoBus.selected = candidateNames(first);
twoBus.selectionScores = scores;
twoBus.candidateNames = candidateNames;
twoBus.matlabVersion = version;
twoBus.settings = struct('trainCount',config.trainCount,'referenceCount',config.referenceCount, ...
    'trainSeed',config.trainSeed,'referenceSeed',config.referenceSeed);
if profile=="full"
    writetable(tableRows,fullfile(config.outputDir,'n05_two_bus_summary.csv'));
    writetable(detailRows,fullfile(config.outputDir,'n05_two_bus_detail.csv'));
    writelines(string(jsonencode(twoBus,PrettyPrint=true)),fullfile(config.outputDir,'n05_two_bus_run.json'));
end
fprintf('按两个交界指标的相对误差选取 IEEE 14 节点候选模型 %s。\n',twoBus.selected);
end
