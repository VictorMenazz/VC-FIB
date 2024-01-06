%% Creación de modelos
basePath = "PractFinal\";
brands = ["Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];
models = {};

for i = 1:length(brands)
    features = [];
    folders = [basePath + brands(i); basePath + "Not" +  brands(i)];

    for j = 1:length(folders)
        files = dir(fullfile(folders(j), '*.jpg'));
        nFeat = size(features, 1);

        for k = 1:length(files)
            featIdx = nFeat + k;
            path = fullfile(folders(j), files(k).name);
            im = imread(path);
            feats = extractHOGLBPFeatures(im);
            feats(end+1) = j;
            features(featIdx, 1:length(feats)) = feats;
        end
    end

    models{i} = createModel(features);
end


%% Pruebas

testFile = basePath + "complex_background\test08.jpg";
im = imread(testFile);
rois = extractROIs(im);

for i = 1:length(rois)
    roi = rois{i};
    %figure;imshow(roi);

    feats = extractHOGLBPFeatures(roi);
    for j = 1:length(models)                                                    
        [res, score] = models{j}(feats);
        results(i, j) = res;
        scores(i, j) = score(1);
    end
end

[m, idx] = max(max(scores));
if m > 0
    disp("DETECTED: " + brands(idx));
else
    disp("NO LOGO DETECTED")
end



