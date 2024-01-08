%% EXPERIMENT: Normal test images
% Evaluate the performance of the trained model using the test set of 
% images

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
good = 0;
total = 0;

for i = 1:length(brands)
    folder = basePath + brands(i) + "Test";
    files = dir(fullfile(folder, '*.jpg'));
    
    % For each file in the test folder
    for k = 1:length(files)
        featIdx = k;
        path = fullfile(folder, files(k).name);
        im = imread(path);
        feats = getFeatures(im);
        
        scores = [];
        results = [];
        for j = 1:length(models)
            % Use the model to predict result
            [res, score] = models{j}(feats);
            % Save results for each individual brand model
            results(j) = res;
            scores(j) = -score(1);
        end
        
        % If model of any logo detects logo, get result of most confident
        % individual model
        if scores(1) > -0.5
            [m, idx] = max(scores(2:end));
            detected = idx + 1;
        else
            detected = 1;
        end
        
        % Display predicted result
        disp("Actual class: " + brands(i) + " DETECTED: " + brands(detected));

        % Compute and display accuracy
        if brands(detected) == brands(i)
            good = good + 1;
        end
        total = total + 1;

        disp("Accuray: " + (good/total * 100) + "%");
    end
end