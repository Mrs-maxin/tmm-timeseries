function [models, diagnostics] = n05_fit_scale_dependence(samples,model)
% 用分块工作后验的对数马氏距离估计跨阶段尺度关联。
groupCount = numel(model.nu);
assert(groupCount>1 && all(model.nu>2),'Scale dependence needs multiple stages with finite scale means.');
alpha = model.nu/2;
groups = arrayfun(@(b)reshape((find(model.groups==b)-1)*model.width+(1:model.width)',1,[]), ...
    1:groupCount,UniformOutput=false);
sampleCount = size(samples,1);
componentCount = numel(model.weights);
radii = zeros(sampleCount,groupCount,componentCount);
score = repmat(log(model.weights),sampleCount,1);
roots = cell(groupCount,componentCount);
for k = 1:componentCount
    centered = samples-model.means(k,:);
    for b = 1:groupCount
        ix = groups{b};
        dim = numel(ix);
        root = chol(model.scatter(ix,ix,k));
        roots{b,k} = root;
        delta = sum((centered(:,ix)/root).^2,2);
        radii(:,b,k) = log(max(delta/dim,realmin));
        a = alpha(b);
        score(:,k) = score(:,k)+gammaln(a+dim/2)-gammaln(a) ...
            -sum(log(diag(root)))-dim/2*log((model.nu(b)-2)*pi) ...
            -(a+dim/2)*log1p(delta/(model.nu(b)-2));
    end
end
posterior = exp(score-max(score,[],2));
posterior = posterior./sum(posterior,2);
observed = zeros(groupCount);
gaussian = zeros(groupCount);
calibrationCount = 65536;
stream = RandStream('mt19937ar','Seed',40721);
baseNormals = randn(stream,calibrationCount,size(samples,2));
for k = 1:componentCount
    weight = posterior(:,k);
    share = mean(weight);
    y = radii(:,:,k);
    y = y-(weight'*y)/sum(weight);
    observed = observed+share*(y'*(weight.*y))/sum(weight);
    normalCoordinates = baseNormals*chol(model.scatter(:,:,k));
    gaussianRadii = zeros(calibrationCount,groupCount);
    for b = 1:groupCount
        ix = groups{b};
        gaussianRadii(:,b) = log(mean((normalCoordinates(:,ix)/roots{b,k}).^2,2));
    end
    gaussian = gaussian+share*cov(gaussianRadii,1);
end
scaleTarget = observed-gaussian;
analyticSD = sqrt(psi(1,alpha));
targetCorrelation = scaleTarget./(analyticSD'*analyticSD);
[a,b] = find(triu(true(groupCount),1));
pairIndex = sub2ind([groupCount,groupCount],a,b);
fitOrder = 22;
correlation = eye(groupCount);
for pair = 1:numel(a)
    first = a(pair);
    second = b(pair);
    goal = scaleTarget(first,second);
    difference = @(rho) copula_log_covariance(alpha([first second]),rho,fitOrder)-goal;
    if difference(-1)>=0
        rho = -1;
    elseif difference(1)<=0
        rho = 1;
    else
        rho = fzero(difference,[-1,1]);
    end
    correlation(first,second) = rho;
    correlation(second,first) = rho;
end
[axes,values] = eig(correlation,'vector');
adjusted = (axes.*max(values',0))*axes';
scale = sqrt(diag(adjusted));
adjusted = adjusted./(scale*scale');
adjusted(1:groupCount+1:end) = 1;

kappaUpper = min(alpha);
objective = @(kappa) gamma_objective(alpha,kappa,a,b,targetCorrelation(pairIndex),fitOrder);
optimum = fminbnd(objective,0,kappaUpper,optimset('TolX',1e-6));
candidates = [0,optimum,kappaUpper];
[~,chosen] = min(arrayfun(objective,candidates));
kappa = candidates(chosen);

models = {model,model};
models{1}.scaleGenerator = @(a,b,order) copula_grid(alpha,a,b,adjusted,order);
models{2}.scaleGenerator = @(a,b,order) common_gamma_grid(alpha,a,b,kappa,order);
gammaScaleCorrelation = eye(groupCount);
for i = 1:numel(a)
    corr = gamma_log_covariance(alpha([a(i),b(i)]),kappa,fitOrder)/prod(analyticSD([a(i),b(i)]));
    gammaScaleCorrelation(a(i),b(i)) = corr;
    gammaScaleCorrelation(b(i),a(i)) = corr;
end
[singularNodes,singularWeights] = copula_grid(alpha,1,2,ones(groupCount),fitOrder);
assert(size(singularNodes,1)==fitOrder && abs(sum(singularWeights)-1)<1e-12 && all(isfinite(singularNodes),'all'), ...
    'Perfectly correlated copula should yield a finite one-dimensional quadrature.');
[gammaDegenerate,weightsDegenerate] = common_gamma_grid([3 3],1,2,3,fitOrder);
assert(size(gammaDegenerate,1)==fitOrder && max(abs(gammaDegenerate(:,1)-gammaDegenerate(:,2)))<1e-12 ...
    && abs(sum(weightsDegenerate)-1)<1e-12,'A fully shared gamma precision should yield one scale.');
diagnostics = struct('nu',model.nu,'observedLogRadiusCovariance',observed, ...
    'conditionalGaussianLogRadiusCovariance',gaussian,'scaleLogCorrelationTarget',targetCorrelation, ...
    'copulaCorrelationBeforeProjection',correlation,'copulaCorrelation',adjusted, ...
    'copulaProjectionFrobenius',norm(adjusted-correlation,'fro'), ...
    'gammaKappa',kappa,'gammaKappaUpper',kappaUpper,'gammaLogScaleCorrelation',gammaScaleCorrelation, ...
    'calibrationCount',calibrationCount,'calibrationSeed',40721,'calibrationOrder',fitOrder);
end

function error = gamma_objective(alpha,kappa,a,b,target,order)
residual = zeros(size(a));
for i = 1:numel(a)
    pair = alpha([a(i) b(i)]);
    sd = sqrt(prod(psi(1,pair)));
    residual(i) = gamma_log_covariance(pair,kappa,order)/sd-target(i);
end
error = sum(residual.^2);
end

function covariance = gamma_log_covariance(alpha,kappa,order)
[shared,weight0] = gamma_rule(kappa,order);
[x,weight1] = gamma_rule(alpha(1)-kappa,order);
[y,weight2] = gamma_rule(alpha(2)-kappa,order);
mean1 = (log(alpha(1)-1)-log(shared+x'))*weight1;
mean2 = (log(alpha(2)-1)-log(shared+y'))*weight2;
covariance = weight0'*((mean1-weight0'*mean1).*(mean2-weight0'*mean2));
end

function covariance = copula_log_covariance(alpha,rho,order)
[scales,weights] = copula_grid(alpha,1,2,[1 rho;rho 1],order);
values = 2*log(scales);
values = values-weights'*values;
covariance = weights'*(values(:,1).*values(:,2));
end

function [roots,weights] = copula_grid(alpha,a,b,correlation,order)
[z,weights] = hermite_rule(order);
if a==b
    roots = inverse_scale_root(z,alpha(a));
else
    rho = max(-1,min(1,correlation(a,b)));
    if abs(rho)>=1-1e-12
        u = z;
        v = sign(rho)*z;
    else
        [left,right] = ndgrid(z,z);
        u = left(:);
        v = rho*u+sqrt(1-rho^2)*right(:);
        weights = reshape(weights*weights',[],1);
    end
    roots = [inverse_scale_root(u,alpha(a)),inverse_scale_root(v,alpha(b))];
end
end

function roots = inverse_scale_root(z,alpha)
gammaQuantile = zeros(size(z));
negative = z<0;
gammaQuantile(negative) = gammaincinv(0.5*erfc(-z(negative)/sqrt(2)),alpha,'upper');
gammaQuantile(~negative) = gammaincinv(0.5*erfc(z(~negative)/sqrt(2)),alpha,'lower');
roots = sqrt((alpha-1)./gammaQuantile);
assert(all(isfinite(roots) & roots>0,'all'),'Copula inverse-gamma nodes must be positive and finite.');
end

function [roots,weights] = common_gamma_grid(alpha,a,b,kappa,order)
if a==b
    [x,weights] = gamma_rule(alpha(a),order);
    roots = sqrt((alpha(a)-1)./x);
else
    [common,w0] = gamma_rule(kappa,order);
    [first,w1] = gamma_rule(alpha(a)-kappa,order);
    [second,w2] = gamma_rule(alpha(b)-kappa,order);
    [h,x,y] = ndgrid(common,first,second);
    [z,p,q] = ndgrid(w0,w1,w2);
    roots = [sqrt((alpha(a)-1)./(h(:)+x(:))),sqrt((alpha(b)-1)./(h(:)+y(:)))];
    weights = z(:).*p(:).*q(:);
end
assert(all(isfinite(roots),'all') && abs(sum(weights)-1)<1e-12,'Invalid coupled gamma quadrature.');
end

function [nodes,weights] = hermite_rule(order)
off = sqrt(1:order-1);
[vectors,nodes] = eig(diag(off,1)+diag(off,-1),'vector');
weights = vectors(1,:)'.^2;
end

function [nodes,weights] = gamma_rule(shape,order)
if shape<1e-10
    nodes = 0;
    weights = 1;
    return
end
index = 1:order-1;
off = sqrt(index.*(index+shape-1));
[vectors,nodes] = eig(diag(shape+2*(0:order-1))+diag(off,1)+diag(off,-1),'vector');
weights = vectors(1,:)'.^2;
end
