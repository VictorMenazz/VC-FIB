%% EXPERIMENT: Complex majority voting
% To try to improve the performance of complex image detection, we
% experimented with a post-processing using multiple models and doing a
% majority voting.

%% 1. Train the models

multi_models = [
    trainModels(@createModelCubicSVM);
    trainModels(@createModelMNN);
    trainModels(@createModelWKNN)
    ];

%%%%%%%%%%%%%% OTHER USED MODELS %%%%%%%%%%%%%%

%   models = trainModels(@createModelQuadSVM);
%   models = trainModels(@createModelEnsemble);

%% 2. Test the models

basePath = "PractFinal\";

brands = ["Nothing" "Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];

% Label representing each complex image correct result
labels = ["IBM" "HP" "Cisco" "Apple" "Intel" "Blackberry" "Daewoo" "Motorola" "Motorola" "Motorola" "Intel" "Daewoo" "HP" "Motorola" "Motorola" "HP" "Blackberry" "Blackberry" "Apple" "Motorola" "Apple" "Motorola" "Apple" "Apple" "Intel" "Intel" "Cisco" "Cisco" "Cisco" "HP" "HP" "HP" "IBM" "IBM" "IBM" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Apple" "Motorola" "Apple" "Apple" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Cisco" "Cisco" "Cisco" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "Intel" "Intel" "Intel" "Intel" "Motorola"];

good = zeros(3, 1);
globalGood = 0;

for n = 1:78 
    testFile = basePath + "complex_background\test" + n + ".jpg";
    im = imread(testFile);

    % Detect possible logos using ROIs
    rois = extractROIsMultiPass(im);
    
    clear scores;
    clear results;
    for i = 1:length(rois)
        roi = rois{i};
        feats = getFeatures(roi);

        for j = 1:size(multi_models, 2)   
            % Use all the models to predict result
            for k = 1:size(multi_models, 1)
                [res, score] = multi_models{k, j}(feats);

                % Save results
                results(i, j, k) = res;
                scores(i, j, k) = -score(1);
            end
        end
    end
    
    for k = 1:size(multi_models, 1)
        % Use only the results where model of any logo detects a logo
        valid_scores = scores(scores(:,1,k) > -0.5, 2:end,k);
    
        % If model of any logo detects logo in any of the sub images, get 
        % result of most confident individual model
        if max(scores(:,1,k) > -0.5) == 1
            % Only use one max function if valid_scores has only one row
            if size(valid_scores, 1) == 1
                [m, idx] = max(valid_scores);
            else
                [m, idx] = max(max(valid_scores));
            end
            detected(k) = idx + 1;
        else
            detected(k) = 1;
        end
        
        % Compute and display accuracy
        if brands(detected(k)) == labels(n)
            good(k) = good(k) + 1;
        end
        disp("DETECTED by " + k + ": " + brands(detected(k)) + " - Accuracy: " + (good(k)/n * 100) + "%");
    end

    % Majority voting
    if detected(1) == detected(2)
        desicion = detected(1);
    elseif detected(2) == detected(3)
        desicion = detected(2);
    elseif detected(3) == detected(1)
        desicion = detected(3);
    else
        desicion = 1;
    end
    
    % Display predicted result
    disp("Actual class: " + labels(n) + " DETECTED: " + brands(desicion));

    % Compute and display accuracy
    if brands(desicion) == labels(n)
        globalGood = globalGood + 1;
    end

    disp("Accuray: " + (globalGood/n * 100) + "%");
end