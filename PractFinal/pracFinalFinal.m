%% Creación de modelos
basePath = "PractFinal\";

brands = ["All" "Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];
%brands = ["Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];
%brands = ["Apple"];
modelsCubicSVM = {};
modelsMNN = {};
modelsWKNN = {};

for i = 1:length(brands)
    features = [];
    %folders = [basePath + brands(i); basePath + "Not" +  brands(i)];
    %folders = [basePath + brands(i); basePath + "Not" +  brands(i); basePath + "AllNot"];
    %folders = [basePath + brands(i); basePath + "Not"];
    
    folders = [basePath + brands(i) + "Train"; basePath + "Not" +  brands(i); basePath + "AllNot"];
    if i == 1
        folders = [basePath + brands(i) + "Train"; basePath + "AllNot"];
    end

    
    for j = 1:length(folders)
        files = dir(fullfile(folders(j), '*.jpg'));
        nFeat = size(features, 1);

        for k = 1:length(files)
            featIdx = nFeat + k;
            path = fullfile(folders(j), files(k).name);
            im = imread(path);
            feats = getFeatures(im);
            feats(end+1) = (j == 1);
            features(featIdx, 1:length(feats)) = feats;
        end
    end

    modelsCubicSVM{i} = createModel(features);
    modelsMNN{i} = createModelMNN(features);
    modelsWKNN{i} = createModelWKNN(features);
    disp("Modelo entrenado: " + (i/length(brands) * 100) + "%")
end

%% Get test features

test_feats = getFeatures(basePath + "AppleTest");
test_features = [];
%test_features(:,2:size(test_feats,2)+1) = test_feats;
%test_features(:,1) = 0;

test_features(:,:) = test_feats;
test_features(:,end+1) = 0;

test_features(end+1,end) = 1;

%% Pruebas

close all;

%n = 8;

%labels = ["Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Cisco" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Intel" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola"];
labels = ["IBM" "HP" "Cisco" "Apple" "Intel" "Blackberry" "Daewoo" "Motorola" "Motorola" "Intel" "Intel" "Daewoo" "HP" "HP" "HP" "HP" "Blackberry" "Blackberry" "Apple" "Apple" "Apple" "Apple" "Apple" "Apple" "Intel" "Intel" "Cisco" "Cisco" "Cisco" "HP" "HP" "HP" "IBM" "IBM" "IBM" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Apple" "Apple" "Apple" "Apple" "Blackberry" "Blackberry" "Blackberry" "Blackberry" "Cisco" "Cisco" "Cisco" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "Daewoo" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "HP" "IBM" "IBM" "IBM" "IBM" "IBM" "IBM" "Intel" "Intel" "Intel" "Intel" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola" "Motorola"];
good = 0;
good1 = 0;
good2 = 0;
good3 = 0;

%for n = 1:288 
for n = 1:84 
testFile = basePath + "complex_background\test" + n + ".jpg";

%testFile = basePath + "All\" + (n - 1) + ".jpg";

im = imread(testFile);
rois = extractROIs_v2(im);

scores1 = [];
scores2 = [];
scores3 = [];
results1 = [];
results2 = [];
results3 = [];

for i = 1:length(rois)
    roi = rois{i};
    %figure;imshow(roi);

    feats = extractHOGLBPFeatures(roi);
    for j = 1:length(modelsCubicSVM)                                                    
        [res1, score1] = modelsCubicSVM{j}(feats);
        results1(i, j) = res1;
        scores1(i, j) = -score1(1);

        [res2, score2] = modelsMNN{j}(feats);
        results2(i, j) = res2;
        scores2(i, j) = -score2(1);

        [res3, score3] = modelsWKNN{j}(feats);
        results3(i, j) = res3;
        scores3(i, j) = -score3(1);
    end
end


valid_scores1 = scores1(scores1(:,1) > -0.5, 2:end);
valid_scores2 = scores2(scores2(:,1) > -0.5, 2:end);
valid_scores3 = scores3(scores3(:,1) > -0.5, 2:end);


if max(scores1(:,1) > -0.5) == 1
    if size(valid_scores1, 1) == 1
        [m, idx] = max(valid_scores1);
    else
        [m, idx] = max(max(valid_scores1));
    end
    detected1 = idx + 1;
else
    detected1 = 1;
end

if max(scores2(:,1) > -0.5) == 1
    if size(valid_scores2, 1) == 1
        [m, idx] = max(valid_scores2);
    else
        [m, idx] = max(max(valid_scores2));
    end
    detected2 = idx + 1;
else
    detected2 = 1;
end

if max(scores3(:,1) > -0.5) == 1
    if size(valid_scores3, 1) == 1
        [m, idx] = max(valid_scores3);
    else
        [m, idx] = max(max(valid_scores3));
    end
    detected3 = idx + 1;
else
    detected3 = 1;
end


if detected1 == detected2
    detected = detected1;
elseif detected2 == detected3
    detected = detected2;
elseif detected3 == detected1
    detected = detected3;
else
    detected = 1;
end

disp("Actual class: " + labels(n) + " DETECTED1: " + brands(detected1)  + " DETECTED2: " + brands(detected2)  + " DETECTED3: " + brands(detected3)  + " FINAL DECISION: " + brands(detected));
if brands(detected) == labels(n)
    good = good + 1;
end

if brands(detected1) == labels(n)
    good1 = good1 + 1;
end
if brands(detected2) == labels(n)
    good2 = good2 + 1;
end
if brands(detected3) == labels(n)
    good3 = good3 + 1;
end


disp("Accuray: " + (good/n * 100) + "%" + "         Acc1: " + (good1/n * 100) + " Acc2: " + (good2/n * 100)  + " Acc3: " + (good3/n * 100));



%disp("Accuray: " + (good/n * 100) + "%");

%if max(scores(:,1) > -0.5) == 1
%    if size(valid_scores, 1) == 1
%        [m, idx] = max(valid_scores);
%    else
%        [m, idx] = max(max(valid_scores));
%    end
%    if brands(idx + 1) == labels(n)
%        good = good + 1;
%    end
%    disp("Actual class: " + labels(n) + " DETECTED: " + brands(idx + 1));
%else
%    if labels(n) == "Nothing"
%        good = good + 1;
%    end    
%    disp("Actual class: " + labels(n) + " DETECTED: Nothing");
%end
%



%[m, idx] = max(max(scores));
%if m > -0.9
%    disp("DETECTED: " + brands(idx));
%    if brands(idx) == labels(n)
%        good = good + 1;
%    end
%
%    disp("Accuray: " + (good/(n) * 100) + "%");
%else
%    disp("NO LOGO DETECTED")
%end

end

%% Pruebas Test

brands = ["Nothing" "Apple" "Blackberry" "Cisco" "Daewoo" "HP" "IBM" "Intel" "Motorola"];
good = 0;
good1 = 0;
good2 = 0;
good3 = 0;
total = 0;

scores1 = [];
scores2 = [];
scores3 = [];
res1 = [];
res2 = [];
res3 = [];

for i = 1:length(brands)
    folder = basePath + brands(i) + "Test";
    files = dir(fullfile(folder, '*.jpg'));
    
    for k = 1:length(files)
        featIdx = k;
        path = fullfile(folder, files(k).name);
        im = imread(path);
        feats = getFeatures(im);
        
        scores = [];
        results = [];
        for j = 1:length(modelsCubicSVM)                                                    
            [res1, score1] = modelsCubicSVM{j}(feats);                                            
            [res2, score2] = modelsMNN{j}(feats);                                            
            [res3, score3] = modelsWKNN{j}(feats);  

            results1(j) = res1;
            scores1(j) = -score1(1);

            results2(j) = res2;
            scores2(j) = -score2(1);

            results3(j) = res3;
            scores3(j) = -score3(1);
        end


        if scores1(1) > -0.5
            [m, idx] = max(scores1(2:end));
            detected1 = idx + 1;
        else
            detected1 = 1;
        end
        if scores2(1) > -0.5
            [m, idx] = max(scores2(2:end));
            detected2 = idx + 1;
        else
            detected2 = 1;
        end
        if scores3(1) > -0.5
            [m, idx] = max(scores3(2:end));
            detected3 = idx + 1;
        else
            detected3 = 1;
        end

        if detected1 == detected2
            detected = detected1;
        elseif detected2 == detected3
            detected = detected2;
        elseif detected3 == detected1
            detected = detected3;
        else
            detected = 1;
        end

        disp("Actual class: " + brands(i) + " DETECTED1: " + brands(detected1)  + " DETECTED2: " + brands(detected2)  + " DETECTED3: " + brands(detected3)  + " FINAL DECISION: " + brands(detected));
        if brands(detected) == brands(i)
            good = good + 1;
        end
        
        if brands(detected1) == brands(i)
            good1 = good1 + 1;
        end
        if brands(detected2) == brands(i)
            good2 = good2 + 1;
        end
        if brands(detected3) == brands(i)
            good3 = good3 + 1;
        end
        
        total = total + 1;

        disp("Accuray: " + (good/total * 100) + "%" + "         Acc1: " + (good1/total * 100) + " Acc2: " + (good2/total * 100)  + " Acc3: " + (good3/total * 100));



        
       %disp("Actual class: " + brands(i) + " DETECTED: " + brands(detected));
       %if brands(detected) == brands(i)
       %    good = good + 1;
       %end
%
       %total = total + 1;
%
       %disp("Accuray: " + (good/total * 100) + "%");
    end
end

%% % Get feautres of folder
%
%function features = getFeatures(folder)
%    files = dir(fullfile(folder, '*.jpg'));
%    for k = 1:length(files)
%        featIdx = k;
%        path = fullfile(folder, files(k).name);
%        im = imread(path);
%        feats = extractHOGLBPFeatures(im);
%        features(featIdx, 1:length(feats)) = feats;
%    end
%end

