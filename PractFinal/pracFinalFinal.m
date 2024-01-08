%% Creación de modelos
basePath = "PractFinal\";
brands = ["All" "Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];
modelsCosts = {[0 1; 15 0], [0 1; 10 0], [0 1; 1 0], [0 1; 5 0], [0 1; 5 0], [0 1; 25 0], [0 1; 2 0], [0 1; 50 0], [0 1; 50 0]};
%brands = ["All"];
models = {};

for i = 1:length(brands)
    features = [];
    %folders = [basePath + brands(i); basePath + "Not" +  brands(i)];
    folders = [basePath + brands(i); basePath + "Not" +  brands(i); basePath + "AllNot"];
    if i == 1 
        folders = [basePath + brands(i); basePath + "AllNot"];
    end
    %folders = [basePath + brands(i)];

    for j = 1:length(folders)
        files = dir(fullfile(folders(j), '*.jpg'));
        nFeat = size(features, 1);

        for k = 1:length(files)
            featIdx = nFeat + k;
            path = fullfile(folders(j), files(k).name);
            im = imread(path);
            feats = extractHOGLBPFeatures(im);
            feats(end+1) = (j == 1);
            features(featIdx, 1:length(feats)) = feats;
        end
    end

    models{i} = createModel(features, modelsCosts{i});
end

%% Get test features

test_feats = getFeatures(basePath + "AllNot");
test_features = [];
%test_features(:,2:size(test_feats,2)+1) = test_feats;
%test_features(:,1) = 0;

test_features(:,:) = test_feats;
test_features(:,end+1) = 0;

test_features(end+1,end) = 1;

%% Pruebas
warning('off')
close all;
clc;

%for n = 1:8
for n = 1:1
n = 11;

testFile = basePath + "complex_background\test" + n + ".jpg";

%testFile = basePath + "Test\1.png";
im = imread(testFile);

se = strel('disk',5);
%im = imclose(im, se);

rois = extractROIs_v2(im);

scores = [];
results = [];

%figure;imshow(im);


countScore = zeros(length(models), 1);

for i = 1:length(rois)
    roi = rois{i};
    %figure;imshow(roi);

    outputFileName = fullfile(basePath + "AllNot", n + "_" + i + ".jpg");
    %imwrite(roi, outputFileName);

    feats = extractHOGLBPFeatures(roi);
    for j = 1:length(models)                                                    
        [res, score] = models{j}(feats);
        results(i, j) = res;
        scores(i, j) = -score(1);
    end

    if (results(i, 1) == 1)
        %countScore = countScore + ((scores(i,:) > 0).*((scores(i,:)+1).^3))';
        countScore = countScore + ((scores(i,:) > 0).*scores(i,:))';
    end
end

positiveScores = scores .* (results == 1);

maxCounts = find(countScore(2:end) == max(countScore(2:end)));
if (length(maxCounts) > 1)
    valid_scores = scores(results(:,1) == 1, maxCounts + 1);
    [m, idx] = max(max(valid_scores));
    disp("DETECTED: " + brands(maxCounts(idx)+1));
else
    disp("DETECTED: " + brands(maxCounts + 1));
end


%if (max(results(:,1)) == 1)
%    valid_scores = scores(results(:,1) == 1, 2:end);
%    [m, idx] = max(max(valid_scores));
%    disp("DETECTED: " + brands(idx+1));
%else
%    disp("NO LOGO DETECTED")
%end


if m > -0.8
else
    
end

end

%% Get feautres of folder

function features = getFeatures(folder)
    files = dir(fullfile(folder, '*.jpg'));
    for k = 1:length(files)
        featIdx = k;
        path = fullfile(folder, files(k).name);
        im = imread(path);
        feats = extractHOGLBPFeatures(im);
        features(featIdx, 1:length(feats)) = feats;
    end
end

