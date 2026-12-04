function api = stage01_qaf_inversion()
% 提供 Stage 0 与 Stage 1 使用的尺度积分和二次仿射反演。
api = struct('settings',@default_settings,'component',@component, ...
    'compile',@compile_form,'scaleAverage',@scale_average,'conditionalTail',@conditional_tail, ...
    'tail',@tail_probability,'compilePair',@compile_pair,'joint',@joint_probability, ...
    'axisKernel',@axis_kernel,'logPhi',@log_phi,'legendre',@legendre_rule);
end

function opt = default_settings()
opt.pMin = 1e-6;
opt.tailMass = 1e-14;
opt.scaleAbs = 2e-10;
opt.scaleRel = 5e-7;
opt.frequencyAbs = 7e-8;
opt.frequencyRel = 1e-7;
opt.radius = 34;
opt.angleOrder = 26;
opt.axisPhase = 1e-5;
opt.damping = 0;
end

function item = component(meanVoltage,scatter,nu)
assert(ismatrix(scatter) && size(scatter,1)==size(scatter,2) ...
    && numel(meanVoltage)==size(scatter,1),'Incompatible mean and scatter dimensions.');
assert(isscalar(nu) && nu>0,'Student-t degrees of freedom must be positive.');
factor = chol((scatter+scatter')/2,'lower');
item = struct('mean',meanVoltage(:),'root',factor,'nu',nu);
end

function spectral = compile_form(item,A,b,c)
assert(isscalar(c) && isreal(c) && isreal(A) && isreal(b),'Use a real quadratic-affine form.');
b = b(:);
m = item.mean;
D = item.root'*((A+A')/2)*item.root;
f = item.root'*(A*m+b);
spectral = diagonalize(D,f,m'*A*m+2*b'*m+c);
end

function spec = diagonalize(D,f,c)
[U,lambda] = eig((D+D')/2,'vector');
orderingTolerance = 64*eps(max([1;abs(lambda)]));
lambda(abs(lambda)<=orderingTolerance) = 0;
spec = struct('D',D,'f',f,'c',c,'U',U,'lambda',lambda,'rotated',U'*f);
end

function logValue = log_phi(spectral,u,s)
% 尺度和频率只改变对角因子，谱分解在频率节点和尺度节点间复用。
denominator = 1-2i*spectral.lambda.*reshape(u.*s,1,[]);
linear = spectral.rotated.^2;
phase = 1i*u*spectral.c+zeros(size(u+s));
body = sum(-0.5*log(denominator)-2*linear.*reshape(u.^2.*s,1,[])./denominator,1);
logValue = phase+reshape(body,size(phase));
end

function [value, diagnostics] = scale_average(nu, evaluate, opt)
if isinf(nu)
    value = evaluate(1);
    diagnostics = struct('truncationMass',0,'quadratureError',0,'delta',0,'waypoints',0);
    return
end
alpha = nu/2;
t = gammaincinv(opt.tailMass/2,alpha,'lower');
ratio = sqrt(t/alpha);
delta = ratio/(1+ratio);
mass = gammainc(alpha*(delta/(1-delta))^2,alpha,'lower');
assert(delta>0 && mass<=opt.tailMass,'The inverse-gamma truncation exceeds the tail budget.');
decades = 10.^(ceil(log10(delta)):0);
waypoints = unique([decades,.22,.35,.50,.65,.80,.92]);
waypoints = waypoints(waypoints>delta & waypoints<1);
[integralValue,errorBound] = quadgk(@weighted_value,delta,1,'Waypoints',waypoints, ...
    'AbsTol',opt.scaleAbs,'RelTol',opt.scaleRel,'MaxIntervalCount',2500);
assert(all(isfinite(integralValue),'all'),'Scale quadrature returned a non-finite estimate.');
value = integralValue;
diagnostics = struct('truncationMass',mass,'quadratureError',errorBound,'delta',delta,'waypoints',numel(waypoints));

    function output = weighted_value(zeta)
        rootScale = (1-zeta)./zeta;
        logWeight = log(2)+alpha*log(alpha)-gammaln(alpha) ...
            +(nu-1)*log(zeta)-(nu+1)*log1p(-zeta)-alpha./rootScale.^2;
        density = exp(logWeight);
        keep = density>0;
        output = zeros(size(zeta));
        output(keep) = density(keep).*evaluate(rootScale(keep).^2);
    end
end

function [value, diagnostics] = tail_probability(form, item, opt)
[value,diagnostics] = scale_average(item.nu,@(s) arrayfun(@(x)conditional_tail(form,x,opt),s),opt);
end

function probability = conditional_tail(form,s,opt)
active = find(form.lambda~=0);
if isempty(active) && ~any(form.rotated)
    probability = double(form.c>0);
    return
end
if isscalar(active) && all(form.rotated==0) && opt.damping==0
    % 中心秩一输出采用沿平方根支割变形的一维反演，以直接计算小尾概率。
    lambda = s*form.lambda(active);
    x = -form.c/lambda;
    if x<=0
        upper = 1;
    else
        cutoff = max(1,sqrt(96/x));
        tailIntegrand = @(y) 2/pi*exp(-x*(1+y.^2)/2)./(1+y.^2);
        split = [.1 .5 1 2 5 10 30 100 1e3 1e4];
        upper = quadgk(tailIntegrand,0,cutoff,'Waypoints',split(split<cutoff), ...
            'AbsTol',1e-16,'RelTol',3e-10);
    end
    if lambda>0
        probability = upper;
    else
        probability = 1-upper;
    end
    return
end
% 频率按条件标准差缩放，避免统一频率上限截断低方差分量。
sigma = sqrt(2*s^2*sum(form.lambda.^2)+4*s*sum(form.rotated.^2));
probability = 1/2+quadgk(@kernel,0,opt.radius, ...
    'Waypoints',frequency_points(opt.radius),'AbsTol',opt.frequencyAbs, ...
    'RelTol',opt.frequencyRel,'MaxIntervalCount',1500)/pi;

    function value = kernel(r)
        u = r/sigma;
        logValue = log_phi(form,u,s);
        value = exp(real(logValue)).*sin(imag(logValue)).*exp(-opt.damping*u)./r;
    end
end

function pair = compile_pair(first,second,order)
[theta,angularWeights] = legendre_rule(order,pi/2);
cosines = cos(theta);
sines = sin(theta);
rayPlus = cell(order,1);
rayMinus = rayPlus;
for k = 1:order
    rayPlus{k} = combination(first,second,cosines(k),sines(k));
    rayMinus{k} = combination(first,second,cosines(k),-sines(k));
end
pair = struct('first',first,'second',second,'cosines',cosines,'sines',sines, ...
    'weights',angularWeights,'plus',{rayPlus},'minus',{rayMinus});
end

function spec = combination(a,b,u,v)
spec = diagonalize(u*a.D+v*b.D,u*a.f+v*b.f,u*a.c+v*b.c);
end

function [value,diagnostics] = joint_probability(pair,item,opt)
[first,second] = deal(pair.first,pair.second);
if ~any(first.lambda) && ~any(first.f)
    [value,diagnostics] = tail_probability(second,item,opt);
    value = value*(first.c>0);
elseif ~any(second.lambda) && ~any(second.f)
    [value,diagnostics] = tail_probability(first,item,opt);
    value = value*(second.c>0);
else
    [value,diagnostics] = scale_average(item.nu,@(s) arrayfun(@(x)conditional_joint(pair,x,opt),s),opt);
end
end

function probability = conditional_joint(pair,s,opt)
% 用统一径向缩放覆盖同一尺度下的两种条件频率。
a = pair.first;
b = pair.second;
sd1 = sqrt(2*s^2*sum(a.lambda.^2)+4*s*sum(a.f.^2));
sd2 = sqrt(2*s^2*sum(b.lambda.^2)+4*s*sum(b.f.^2));
radialScale = min(sd1,sd2);
parts = zeros(size(pair.weights));
for k = 1:numel(parts)
    parts(k) = quadgk(@(r)radial_kernel(pair,k,r,s,radialScale,opt), ...
        0,opt.radius,'Waypoints',frequency_points(opt.radius), ...
        'AbsTol',opt.frequencyAbs,'RelTol',opt.frequencyRel,'MaxIntervalCount',1200);
end
p1 = conditional_tail(a,s,opt);
p2 = conditional_tail(b,s,opt);
probability = (p1+p2)/2-1/4+(pair.weights'*parts)/(2*pi^2);
end

function value = radial_kernel(pair,k,r,s,radialScale,opt)
u = pair.cosines(k)*r/radialScale;
v = pair.sines(k)*r/radialScale;
w = r/radialScale;
h = stable_kernel(pair.first,pair.second,pair.plus{k},pair.minus{k},u,v,w,s,opt);
value = h.*r/radialScale^2.*exp(-opt.damping*(u+v));
end

function value = axis_kernel(first,second,u,v,s,opt)
% 供独立基准在坐标轴及其邻域直接计算未阻尼被积函数。
assert(isscalar(u) && isscalar(v),'The axis diagnostic accepts one frequency pair.');
if u==0 || v==0
    value = stable_kernel(first,second,[],[],u,v,0,s,opt);
    return
end
w = hypot(u,v);
positive = combination(first,second,u/w,v/w);
negative = combination(first,second,u/w,-v/w);
value = stable_kernel(first,second,positive,negative,u,v,w,s,opt);
end

function value = stable_kernel(a,b,positive,negative,u,v,w,s,opt)
phase1 = abs(u)*(abs(a.c)+s*sum(abs(a.lambda))+2*sqrt(s)*norm(a.f));
phase2 = abs(v)*(abs(b.c)+s*sum(abs(b.lambda))+2*sqrt(s)*norm(b.f));
nearU = phase1<=opt.axisPhase;
nearV = phase2<=opt.axisPhase;
value = zeros(size(u));
use = ~nearU & ~nearV;
if any(use)
    plus = log_phi(positive,w(use),s);
    minus = log_phi(negative,w(use),s);
    value(use) = real_difference(minus,plus)./(u(use).*v(use));
end
useV = ~nearU & nearV;
useU = nearU & ~nearV;
value(useV) = axis_limit(a,b,u(useV),s);
value(useU) = axis_limit(b,a,v(useU),s);
if any(nearU & nearV)
    meanA = a.c+s*trace(a.D);
    meanB = b.c+s*trace(b.D);
    crossMoment = meanA*meanB+2*s^2*sum(a.D.*b.D,'all')+4*s*(a.f'*b.f);
    value(nearU & nearV) = 2*crossMoment;
end
end

function value = axis_limit(a,b,u,s)
u = u(:)';
diagonal = 1./(1-2i*s*a.lambda.*u);
eta = 2i*sqrt(s)*a.rotated.*(diagonal.*u);
D2 = a.U'*b.D*a.U;
f2 = a.U'*b.f;
moment = b.c+2*sqrt(s)*(f2'*eta)+s*(sum(eta.*(D2*eta),1)+diag(D2)'*diagonal);
value = 2*imag(exp(log_phi(a,u,s)).*moment)./u;
end

function v = real_difference(a,b)
v = zeros(size(a));
larger = real(a)>=real(b);
v(larger) = -real(exp(a(larger)).*expm1(b(larger)-a(larger)));
v(~larger) = real(exp(b(~larger)).*expm1(a(~larger)-b(~larger)));
end

function points = frequency_points(limit)
points = [.25 .75 1.5 3 6 12 24 48 96];
points = points(points<limit);
end

function [nodes,weights] = legendre_rule(order,limit)
indices = 1:order-1;
off = indices./sqrt(4*indices.^2-1);
[V,d] = eig(diag(off,1)+diag(off,-1),'vector');
nodes = limit*(1+d)/2;
weights = limit*V(1,:)'.^2;
end
