function runSummary = TMMTimeseries_case2bus(projectRoot, paperId)
%% TMMTimeseries_case2bus
% Calculate paired two-bus AC voltages and low-voltage flags for claim C1.

if nargin < 1 || strlength(string(projectRoot)) == 0
    projectRoot = string(fileparts(mfilename("fullpath")));
else
    projectRoot = string(projectRoot);
end
if nargin < 2
    paperId = "";
end

addpath(char(projectRoot));
[paperResultDir, paperId] = TMMTimeseries_utils.workflow.resolve_paper_result_dir(projectRoot, paperId);

config = struct();
config.projectRoot = projectRoot;
config.paperId = paperId;
config.name = "case2bus";
config.network = "Two buses with one PQ bus and a fixed slack voltage";
config.description = "Two-period source and load examples with paired AC voltages";
config.claim = "C1";
config.evidenceId = "E01";
config.figurePlanId = "FP-C1";
config.entryFunction = "TMMTimeseries_case2bus";
config.command = string(sprintf('%s(pwd, "%s")', config.entryFunction, paperId));
config.workflowStatus = "diagnostic";
config.dataDir = fullfile(projectRoot, "data", config.name);
config.inputFile = fullfile(config.dataDir, "source_load.csv");
config.cacheDir = fullfile(projectRoot, "cache", config.name);
config.resultDir = fullfile(paperResultDir, config.name);
config.figureDir = fullfile(config.resultDir, "figures");
config.seed = 0;
config.solver = "Closed-form high-voltage two-bus AC solution";
config.baseMVA = 1.0;
config.lineResistancePu = 0.08;
config.lineReactancePu = 0.06;
config.voltageMinPu = 0.95;
config.powerResidualTolerancePu = 1e-10;

tracker = TMMTimeseries_utils.workflow.create_step_tracker(3, config.name);
trackerCleanup = onCleanup(@() tracker.close("aborted"));
runContext = struct();
runContext.invokedAt = string(datetime("now", "Format", "yyyy-MM-dd HH:mm:ss"));
stage = struct("index", 3, "name", "prepare and read paired inputs");
try
    tracker.update(1, stage.name);
    runContext.runState = TMMTimeseries_utils.workflow.prepare_case_run(config);
    runContext.caseData = TMMTimeseries_utils.io.load_case_inputs(config);
    sourceLoad = readtable(config.inputFile, TextType="string");
    runContext.caseData.status = "completed";

    stage = struct("index", 4, "name", "solve AC voltages and count paired low-voltage events");
    tracker.update(2, stage.name);
    [periods, trajectories] = TMMTimeseries_core.powerflow.evaluate_two_period_voltage(sourceLoad, config);
    runContext.proposedResults = struct("status", "not_applicable");
    runContext.baselineResults = struct("status", "not_applicable");
    runContext.metrics = struct("status", "completed");

    stage = struct("index", 7, "name", "write diagnostic tables and run manifest");
    tracker.update(3, stage.name);
    periodFile = fullfile(config.resultDir, "period_voltages.csv");
    trajectoryFile = fullfile(config.resultDir, "paired_voltages.csv");
    summaryFile = fullfile(config.resultDir, "summary.txt");
    manifestFile = fullfile(config.resultDir, "run_manifest.json");
    writetable(periods, periodFile);
    writetable(trajectories, trajectoryFile);
    TMMTimeseries_utils.io.write_summary(summaryFile, struct( ...
        "trajectoryCount", height(trajectories), ...
        "bothLowCount", nnz(trajectories.bothLow), ...
        "historicalFractionInExample", mean(trajectories.bothLow), ...
        "voltageMinPu", config.voltageMinPu, ...
        "maxPowerResidualPu", max(periods.powerResidualPu)));
    runContext.outputFiles = struct("status", "completed", "summaryFile", summaryFile, ...
        "manifestFile", manifestFile, "files", [periodFile; trajectoryFile; summaryFile]);
    runContext.figureOutputs = struct("status", "not_applicable");
    runSummary = TMMTimeseries_utils.workflow.finalize_case_run(config, runContext.runState, ...
        runContext.caseData, runContext.proposedResults, runContext.baselineResults, ...
        runContext.metrics, runContext.outputFiles, runContext.figureOutputs);
    tracker.complete();
    clear trackerCleanup
catch runError
    tracker.fail(runError);
    try
        TMMTimeseries_utils.workflow.finalize_failed_case_run(config, ...
            stage, runError, runContext);
    catch manifestError
        runError = addCause(runError, manifestError);
    end
    clear trackerCleanup
    rethrow(runError);
end
end
