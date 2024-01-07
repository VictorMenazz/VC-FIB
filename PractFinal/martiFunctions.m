close all;
clear all;

for i = 1:8
%for i = 1:1
    I1 = im2gray(imread("PractFinal\complex_background\test0" + i + ".jpg"));
    %I2 = im2gray(imread("IBM\2.jpg"));


    %I1 = im2gray(imread("test_H.png"));
    
    %detectBRISKFeatures | detectHarrisFeatures | detectMinEigenFeatures | detectFASTFeatures | detectSURFFeatures | detectMSERFeatures | detectKAZEFeatures

    %points1 = detectORBFeatures(I1);
    points1 = detectBRISKFeatures(I1);
    %points2 = detectORBFeatures(I2);
    
    figure;
    imshow(I1);
    title('100 Strongest Point Features from Box Image');
    hold on;
    strongPoints = selectStrongest(points1, 20);
    
    [r, c] = size(I1);
    res = false(size(I1));
 
    [cols, rows] = meshgrid(1:c, 1:r);
    for j = 1:size(strongPoints)
        radius = strongPoints.Scale(j) * 1;
        circle = ((rows - strongPoints.Location(j, 2)).^2 + (cols - strongPoints.Location(j, 1)).^2) <= radius^2;
        res = res | circle;
    end
    
    figure;
    combined = min(I1 + uint8(res*256), 256);
    imshow(combined);
    hold on;
    plot(strongPoints);

    boxes = regionprops(res,'Boundingbox');
    figure;imshow(I1);title('bounding boxes')
    for j = 1:size(boxes)
        BB = boxes(j).BoundingBox;
        rectangle('Position', [BB(1),BB(2),BB(3),BB(4)],'EdgeColor','r','LineWidth',1) ;
    end
    
    outputFolder = ['PractFinal\extracted_ROIs' num2str(i)];
    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end
    for k = 1:size(boxes, 1)
        % Extract ROI using bounding box
        BB = boxes(k).BoundingBox;
        x = BB(1);
        y = BB(2);
        width = BB(3);
        height = BB(4);
        
        % Ensure the bounding box stays within image boundaries
        x = max(1, x);
        y = max(1, y);
        width = min(width, size(I1, 2) - x);
        height = min(height, size(I1, 1) - y);
    
        % Extract ROI
        if width > 0 && height > 0
             % Extract ROI
            roi = imcrop(I1, [x, y, width, height]);
            resizedIm = imresize(roi, [256, 256]);
            % Save the extracted ROI as an individual image
            outputFileName = fullfile(outputFolder, ['ROI_' num2str(k) '.png']);
            imwrite(resizedIm, outputFileName);
        else
            disp(['Skipping invalid bounding box at index ' num2str(k)]);
        end
    end
end

%%
% Read the image
img = imread('PractFinal\complex_background\test04.jpg');

% Detect ORB features
points1 = detectORBFeatures(rgb2gray(img));
points = selectStrongest(points1, 200);

% Extract bounding boxes around the detected points
boundingBoxes = [points.Location(:, 1) - 20, points.Location(:, 2) - 20, 40*ones(size(points, 1), 1), 40*ones(size(points, 1), 1)];

% Crop ROIs from the image using the bounding boxes
ROIs = cell(size(boundingBoxes, 1), 1);
for i = 1:size(boundingBoxes, 1)
    ROIs{i} = imcrop(img, boundingBoxes(i, :));
end

% Display the original image with detected points and bounding boxes
figure;
imshow(img);
hold on;
plot(points);
for i = 1:size(boundingBoxes, 1)
    rectangle('Position', boundingBoxes(i, :), 'EdgeColor', 'r', 'LineWidth', 1.5);
end
title('Detected Points and Bounding Boxes');

% Compute HOG features for each ROI
hogFeatures = cell(size(ROIs));
for i = 1:numel(ROIs)
    % Preprocess the ROI if needed (e.g., resize to a fixed size)
    preprocessedROI = imresize(ROIs{i}, [64, 64]);

    % Compute HOG features
    hogFeatures{i} = extractHOGFeatures(preprocessedROI);
end

% Now hogFeatures contains the HOG features for each ROI
disp('HOG features for each ROI:');