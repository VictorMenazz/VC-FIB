im = rgb2gray(imread("Apple\14.jpg"));

%points = detectSIFTeatures(im);
points = detectSURFFeatures(im);
figure;
imshow(im);
title('100 Strongest Point Features from Box Image');
hold on;
plot(selectStrongest(points, 5));

feats = extractFeatures(im, selectStrongest(points, 5));


matchFeatures