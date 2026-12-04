function report = run_stage0_numerics()
% 计算求积和反演数值基准并保存误差、容差和耗时。
testDir = fileparts(mfilename('fullpath'));
projectRoot = fileparts(testDir);
output = fullfile(testDir,'stage01');
if ~isfolder(output)
    mkdir(output);
end
api = stage01_qaf_inversion();
base = api.settings();
fine = base;
fine.angleOrder = 40;
fine.radius = 58;
fine.scaleAbs = 3e-10;
fine.frequencyAbs = 2e-8;

fprintf('Stage 0 计算一元 Student-t 平方尾概率。\n');
rankOpt = fine;
rankOpt.tailMass = 2e-23;
rankOpt.scaleAbs = 2e-18;
rankOpt.scaleRel = 2e-9;
rankComponent = api.component(0,1,5);
thresholds = [1,9,400,1600,1e4,1e6];
rows = cell(0,1);
for x = thresholds
    timer = tic;
    form = api.compile(rankComponent,1,0,-x);
    [p,d] = api.tail(form,rankComponent,rankOpt);
    reference = betainc(5/(5+x),5/2,1/2);
    rows{end+1} = result_row("a_t5_square","rank_one_contour",x,p,reference,toc(timer),d,base.pMin); %#ok<AGROW>
end

fprintf('Stage 0 计算秩退化一次输出和不定二次型基准。\n');
comp = api.component(zeros(4,1),eye(4),Inf);
tComp = api.component(zeros(4,1),eye(4),7);
linear = api.compile(tComp,zeros(4),[.4;0;0;0],-.5);
timer = tic;
[p,d] = api.tail(linear,tComp,fine);
tail = .5*betainc(7/(7+(.5/.8)^2),7/2,.5);
rows{end+1} = result_row("b_affine_t7","gil_pelaez",0,p,tail,toc(timer),d,base.pMin);

A1 = blkdiag([.16 .07;.07 -.09],zeros(2));
A2 = blkdiag([-.07 .12;.12 .10],zeros(2));
b1 = [.08;.03;.36;0];
b2 = [-.05;.07;0;.42];
c1 = -.22;
c2 = -.09;
first = api.compile(comp,A1,b1,c1);
second = api.compile(comp,A2,b2,c2);
mixed = api.compile(comp,A1-.67*A2,b1-.67*b2,c1-.67*c2);
assert(norm(A1*A2-A2*A1,'fro')>0.01,'Indefinite benchmark forms must not commute.');
assert(all([min(first.lambda),min(second.lambda)]<0) ...
    && all([max(first.lambda),max(second.lambda)]>0),'Both quadratic matrices must be indefinite.');
davies = cell(1,3);
for j = 1:3
    allForms = {first,second,mixed};
    form = allForms{j};
    timer = tic;
    estimate = api.conditionalTail(form,1,fine);
    seconds = toc(timer);
    [reference,info] = davies_probability(form,projectRoot);
    rows{end+1} = result_row("b_davies","gil_pelaez",j,estimate,reference,seconds,empty_diag(),base.pMin); %#ok<AGROW>
    davies{j} = info;
end
[baseNodes,weights] = normal_grid(72);
[refNodes,refWeights] = normal_grid(100);
[g1,g2] = conditional_means(refNodes,A1,b1,c1,A2,b2,c2);
[g1a,g2a] = conditional_means(baseNodes,A1,b1,c1,A2,b2,c2);
sigmas = [2*b1(3),2*b2(4)];
refp = refWeights'*(normal_cdf(g1/sigmas(1)).*normal_cdf(g2/sigmas(2)));
refCoarse = weights'*(normal_cdf(g1a/sigmas(1)).*normal_cdf(g2a/sigmas(2)));
assert(abs(refp-refCoarse)<1e-11,'Conditional Gaussian reference failed refinement.');
for profile = 1:2
    opt = base;
    if profile==2
        opt = fine;
    end
    timer = tic;
    compiled = api.compilePair(first,second,opt.angleOrder);
    [p,d] = api.joint(compiled,comp,opt);
    rows{end+1} = result_row("b_indefinite_pair","polar_"+profile,0,p,refp,toc(timer),d,base.pMin); %#ok<AGROW>
end

frequencyPairs = [.8 .6;.85 0;.85 1e-14;0 .73;1e-14 .73;0 0;1e-14 1e-14];
axisRows = table();
for index = 1:size(frequencyPairs,1)
    u = frequencyPairs(index,1);
    v = frequencyPairs(index,2);
    stabilized = api.axisKernel(first,second,u,v,1,fine);
    independent = 2*refWeights'*(sine_quotient(u,g1).*sine_quotient(v,g2)) ...
        *exp(-(u*sigmas(1))^2/2-(v*sigmas(2))^2/2);
    naive = NaN;
    if u*v~=0
        positive = api.compile(comp,u*A1+v*A2,u*b1+v*b2,u*c1+v*c2);
        negative = api.compile(comp,u*A1-v*A2,u*b1-v*b2,u*c1-v*c2);
        naive = (real(exp(api.logPhi(negative,1,1)))-real(exp(api.logPhi(positive,1,1))))/(u*v);
    end
    row = table(u,v,stabilized,independent,abs(stabilized-independent),naive,abs(naive-independent), ...
        VariableNames=["U","V","Stabilized","Reference","AbsError","DirectDifference","DirectAbsError"]);
    axisRows = [axisRows;row]; %#ok<AGROW>
end

fprintf('Stage 0 比较两时段低电压反演与圆盘条件积分。\n');
means = [.969,-.031,.954,-.040;.937,-.041,.929,-.047]';
sd = [.016 .011 .019 .012];
corr = [1 .15 .58 .08;.15 1 .12 .37;.58 .12 1 .10;.08 .37 .10 1];
scatter = (sd'*sd).*corr;
nu = [8,13];
mixtureWeights = [.63,.37];
limit = .95^2;
scaleVoltage = .040;
A = {diag([-1,-1,0,0])/scaleVoltage,diag([0,0,-1,-1])/scaleVoltage};
circle = struct();
n04 = run_block_tmm_weather("tools");
circleSettings = n04.config;
circleSettings.voltageLimit = .95;
circleSettings.normalOrders = [24,38];
circleSettings.correlationOrder = 20;
for k = 1:numel(nu)
    scale = (1+.16*(k-1))*scatter;
    item = api.component(means(:,k),scale,nu(k));
    firstVoltage = api.compile(item,A{1},zeros(4,1),limit/scaleVoltage);
    secondVoltage = api.compile(item,A{2},zeros(4,1),limit/scaleVoltage);
    timer = tic;
    integrationRules = n04.rules(circleSettings,2);
    lowerRules = n04.rules(circleSettings,1);
    query = struct('means',means(:,k)','scatter',scale,'weights',1,'roots',[1,1],'scaleWeights',1);
    [reference,refError] = api.scaleAverage(item.nu, ...
        @(s)arrayfun(@(x)circle_conditional(n04,query,x,circleSettings,integrationRules),s),fine);
    referenceTime = toc(timer);
    referenceCoarse = api.scaleAverage(item.nu, ...
        @(s)arrayfun(@(x)circle_conditional(n04,query,x,circleSettings,lowerRules),s),fine);
    circle(k).reference = reference; %#ok<AGROW>
    circle(k).referenceTime = referenceTime;
    circle(k).referenceRefinementDelta = abs(reference-referenceCoarse);
    circle(k).referenceOuter = refError;
    % 使用逆尺度的独立广义 Gauss-Laguerre 规则再核对圆盘积分。
    for order = [88,176]
        [roots,weight] = n04.laguerre(nu(k),order);
        query.roots = repmat(roots*sqrt(nu(k)/(nu(k)-2)),1,2);
        query.scaleWeights = weight;
        circle(k).laguerreReference(1+(order==176)) = n04.voltageProbability(query,circleSettings,integrationRules);
    end
    for profile = 1:2
        opt = base;
        if profile==2
            opt = fine;
        end
        timer = tic;
        compiled = api.compilePair(firstVoltage,secondVoltage,opt.angleOrder);
        [p,d] = api.joint(compiled,item,opt);
        seconds = toc(timer);
        rows{end+1} = result_row("c_two_bus_circle","polar_"+profile,k,p,reference,seconds,d,base.pMin); %#ok<AGROW>
        circle(k).estimate(profile) = p;
        circle(k).seconds(profile) = seconds;
    end
end
p = [circle.estimate];
totals = reshape(p,2,[])*mixtureWeights';
reference = [circle.reference]*mixtureWeights';
for profile = 1:2
    rows{end+1} = result_row("c_two_bus_circle_mixture","polar_"+profile,0,totals(profile), ...
        reference,sum(arrayfun(@(k)k.seconds(profile),circle)),empty_diag(),base.pMin); %#ok<AGROW>
end
allRows = vertcat(rows{:});
disp(allRows);
disp(axisRows);
report = struct('matlab',version,'architecture',computer,'optionsCoarse',base,'optionsFine',fine, ...
    'rankSquareOptions',rankOpt,'davies',[davies{:}],'pairReferenceGHDelta',abs(refp-refCoarse), ...
    'circle',circle,'circleMeans',means,'circleScatterFirst',scatter,'circleNu',nu,'circleWeights',mixtureWeights, ...
    'checks',struct('tSquareReportedTailMaxRelative',max(allRows.RelError( ...
    allRows.Case=="a_t5_square" & allRows.Reference>=base.pMin)), ...
    'daviesMaxAbsolute',max(allRows.AbsError(allRows.Case=="b_davies")), ...
    'maximumAxisKernelError',max(axisRows.AbsError), ...
    'circleMixtureFineAbsolute',abs(totals(end)-reference), ...
    'circleMixtureRefinementDelta',abs(diff(totals)), ...
    'maximumIndependentCircleOuterDifference',max(arrayfun(@(x)abs(x.reference-x.laguerreReference(2)),circle))));
assert(report.checks.tSquareReportedTailMaxRelative<1e-5 ...
    && all(allRows.RelError(allRows.Case=="a_t5_square")<1e-4), ...
    'The closed Student-t squared-tail accuracy check failed.');
assert(report.checks.daviesMaxAbsolute<2e-8 && report.checks.maximumAxisKernelError<2e-8, ...
    'The Davies or removable-axis accuracy check failed.');
assert(allRows.AbsError(allRows.Case=="b_affine_t7")<2e-8 ...
    && all(allRows.AbsError(allRows.Case=="b_indefinite_pair")<2e-8), ...
    'An affine or indefinite-form benchmark was outside tolerance.');
assert(report.checks.circleMixtureFineAbsolute<2e-7 ...
    && report.checks.maximumIndependentCircleOuterDifference<2e-7, ...
    'The circular conditional integral and joint inversion exceed the acceptance tolerance.');
writetable(allRows,fullfile(output,'stage0_probability_errors.csv'));
writetable(axisRows,fullfile(output,'stage0_axis_errors.csv'));
writelines(string(jsonencode(report,PrettyPrint=true)),fullfile(output,'stage0_run.json'));
end

function probability = circle_conditional(tools,query,s,configuration,rules)
query.roots(:) = sqrt(s);
probability = tools.voltageProbability(query,configuration,rules);
end

function row = result_row(group,method,threshold,p,ref,seconds,info,limit)
row = table(group,method,threshold,p,ref,abs(p-ref),abs(p-ref)/ref,seconds, ...
    info.truncationMass,info.quadratureError,ref>=limit, ...
    VariableNames=["Case","Method","ThresholdOrComponent","Estimate","Reference","AbsError", ...
    "RelError","Seconds","OmittedScaleMass","ScaleErrorEstimate","AtOrAbovePmin"]);
end

function info = empty_diag()
info = struct('truncationMass',0,'quadratureError',0);
end

function y = sine_quotient(a,x)
if a==0
    y = x;
else
    y = sin(a*x)/a;
end
end

function [first,second] = conditional_means(x,A1,b1,c1,A2,b2,c2)
first = sum((x*A1(1:2,1:2)).*x,2)+2*x*b1(1:2)+c1;
second = sum((x*A2(1:2,1:2)).*x,2)+2*x*b2(1:2)+c2;
end

function value = normal_cdf(x)
value = erfc(-x/sqrt(2))/2;
end

function [nodes,w] = normal_grid(order)
off = sqrt(1:order-1);
[U,L] = eig(diag(off,1)+diag(off,-1),'vector');
[x,y] = ndgrid(L,L);
nodes = [x(:),y(:)];
w = reshape(U(1,:)'.^2*U(1,:).^2,[],1);
end

function [tail,info] = davies_probability(form,projectRoot)
% 使用只安装在缓存目录或系统 R 库中的 AS 155 包独立复核。
cacheLibrary = fullfile(projectRoot,'cache','stage01-r-lib');
previous = getenv('TMM_STAGE01_RLIB');
guard = onCleanup(@()setenv('TMM_STAGE01_RLIB',previous)); %#ok<NASGU>
if isfolder(cacheLibrary)
    setenv('TMM_STAGE01_RLIB',cacheLibrary);
end
use = form.lambda~=0;
lambda = form.lambda(use);
delta = form.rotated(use).^2./lambda.^2;
sigma = 2*norm(form.rotated(~use));
q = -form.c+sum(form.rotated(use).^2./lambda);
lambdaR = strjoin(compose('%.17g',lambda'),',');
deltaR = strjoin(compose('%.17g',delta'),',');
code = sprintf(['p=Sys.getenv("TMM_STAGE01_RLIB");' ...
    'if(nchar(p))suppressMessages(library(CompQuadForm,lib.loc=p))else suppressMessages(library(CompQuadForm));' ...
    'x=davies(%.17g,lambda=c(%s),' ...
    'h=rep(1,%d),delta=c(%s),sigma=%.17g,lim=1000000,acc=1e-10);' ...
    'cat(sprintf("%%.17g %%d %%s",x$Qq,x$ifault,packageVersion("CompQuadForm")))'], ...
    q,lambdaR,nnz(use),deltaR,sigma);
script = [tempname,'.R'];
writelines(string(code),script);
scriptGuard = onCleanup(@()delete(script)); %#ok<NASGU>
timer = tic;
[status,output] = system(sprintf('Rscript --vanilla "%s"',script));
seconds = toc(timer);
assert(status==0,'AS 155 reference failed; install R CompQuadForm. Output: %s',output);
fields = split(strtrim(string(output)));
tail = str2double(fields(1));
fault = str2double(fields(2));
assert(fault==0 && isfinite(tail),'Davies returned ifault %g.',fault);
info = struct('ifault',fault,'packageVersion',fields(3),'accuracyRequest',1e-10,'seconds',seconds);
end
