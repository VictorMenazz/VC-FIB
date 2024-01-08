function models = trainModels(createModelFunction)
    basePath = "PractFinal\";
    brands = ["Any" "Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];

    models = {};
    
    for i = 1:length(brands)
        features = [];
    
        % Use folders <brand>Train (positive class), Not<brand>Train (negative class)
        % and NotAll (negative class)
        folders = [basePath + brands(i) + "Train"; basePath + "Not" +  brands(i); basePath + "NotAny"];
        if i == 1
            folders = [basePath + brands(i) + "Train"; basePath + "NotAny"];
        end
    
        for j = 1:length(folders)
            % Get all files for folder
            files = dir(fullfile(folders(j), '*.jpg'));
            nFeat = size(features, 1);
    
            % Get the features of each file
            for k = 1:length(files)
                featIdx = nFeat + k;
                path = fullfile(folders(j), files(k).name);
                im = imread(path);
                feats = getFeatures(im);
                % Set class
                feats(end+1) = (j == 1);
                features(featIdx, 1:length(feats)) = feats;
            end
        end
    
        % Train model
        models{i} = createModelFunction(features);
        disp("Modelos entrenado: " + (i/length(brands) * 100) + "%")
    end
end