%% EXPERIMENT: Complex test images
% Evaluate the performance of the trained model using complex images
% Complex images requiere to detect first where could possibly be the logos

%% 1. Train the models

models = trainModels(@createModelCubicSVM);

%%%%%%%%%%%%%% OTHER USED MODELS %%%%%%%%%%%%%%

%   models = trainModels(@createModelQuadSVM);
%   models = trainModels(@createModelEnsemble);
%   models = trainModels(@createModelMNN);
%   models = trainModels(@createModelWKNN);

%% 2. Test the models

basePath = "PractFinal\";

brands = ["Nothing" "Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];

% Label representing each complex image correct result
labels = ["IBM" "HP" "Cisco" "Apple" "Intel" "Blackberry" "Daewoo" "Motorola" "Motorola" "Intel" "Intel" "Daewoo" "HP" "HP" "HP" "HP" "Blackberry" "Blackberry" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Intel" "Intel" "Cisco" "Cisco" "Cisco" "HP" "HP" "HP" "IBM" "IBM" "IBM" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Apple" "Apple" "Apple" "Apple" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Cisco" "Cisco" "Cisco" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "Intel" "Intel" "Intel" "Intel" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola"];

good = 0;

for n = 1:84 
    testFile = basePath + "complex_background\test" + n + ".jpg";
    im = imread(testFile);

    % Detect possible logos using ROIs
    rois = extractROIsMultiPass(im);
    
    scores = [];
    results = [];
    for i = 1:length(rois)
        roi = rois{i};
        feats = getFeatures(roi);

        for j = 1:length(models)   
            % Use the model to predict result                                                 
            [res, score] = models{j}(feats);
            % Save results for each individual brand model and sub image
            results(i, j) = res;
            scores(i, j) = -score(1);
        end
    end
    
    % Use only the results where model of any logo detects a logo
    valid_scores = scores(scores(:,1) > -0.5, 2:end);

    % If model of any logo detects logo in any of the sub images, get 
    % result of most confident individual model
    if max(scores(:,1) > -0.5) == 1
        % Only use one max function if valid_scores has only one row
        if size(valid_scores, 1) == 1
            [m, idx] = max(valid_scores);
        else
            [m, idx] = max(max(valid_scores));
        end
        detected = idx + 1;
    else
        detected = 1;
    end
    
    % Display predicted result
    disp("Actual class: " + labels(n) + " DETECTED: " + brands(detected));

    % Compute and display accuracy
    if brands(detected) == labels(n)
        good = good + 1;
    end

    disp("Accuray: " + (good/n * 100) + "%");
end