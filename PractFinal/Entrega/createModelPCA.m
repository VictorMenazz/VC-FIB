function predictFunction = createModelPCA(features)
    predictors = features(:, 1:end-1);
    response = features(:, end);

    numericPredictors = predictors;
    numericPredictors(isinf(numericPredictors)) = NaN;
    [pcaCoefficients, pcaScores, ~, ~, explained, pcaCenters] = pca(...
        numericPredictors);
    % Keep enough components to explain the desired amount of variance.
    explainedVarianceToKeepAsFraction = 95/100;
    numComponentsToKeep = find(cumsum(explained)/sum(explained) >= explainedVarianceToKeepAsFraction, 1);
    pcaCoefficients = pcaCoefficients(:,1:numComponentsToKeep);
    predictors = [array2table(pcaScores(:,1:numComponentsToKeep))];

    costMatrix = [0 1; 1 0];
       
    model = fitcsvm(predictors, response, ...
        'KernelFunction', 'polynomial', ...
        'PolynomialOrder', 3, ...
        'KernelScale', 'auto', ...
        'BoxConstraint', 1, ...
        'Cost', costMatrix, ...
        'Standardize', true);

    pcaTransformationFcn = @(x) [ array2table((x - pcaCenters) * pcaCoefficients)];
    predictFunction = @(x) predict(model, pcaTransformationFcn(x));
end