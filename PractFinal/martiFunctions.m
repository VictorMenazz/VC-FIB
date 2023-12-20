close all;
for i = 1:8
    I1 = im2gray(imread("complex_background\test0" + i + ".jpg"));
    %I2 = im2gray(imread("IBM\2.jpg"));
    
    
    points1 = detectORBFeatures(I1);
    %points2 = detectORBFeatures(I2);
    
    figure;
    imshow(I1);
    title('100 Strongest Point Features from Box Image');
    hold on;
    plot(selectStrongest(points1, 300));
    %plot(points1);
end