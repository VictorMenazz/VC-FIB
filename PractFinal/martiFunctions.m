close all;
%for i = 1:8
for i = 4:4
    I1 = im2gray(imread("PractFinal\complex_background\test0" + i + ".jpg"));
    %I2 = im2gray(imread("IBM\2.jpg"));
    
    
    points1 = detectORBFeatures(I1);
    %points2 = detectORBFeatures(I2);
    
    %figure;
    %imshow(I1);
    title('100 Strongest Point Features from Box Image');
    %hold on;
    strongPoints = selectStrongest(points1, 300);
    
    back = zeros(size(I1));
    f = figure;title('blobs')
    imshow(back);
    hold on;
    for j = 1:size(strongPoints)
        plot(strongPoints.Location(j, 1), strongPoints.Location(j, 2), '.w', 'MarkerSize', strongPoints.Scale(j) * 75)
    end

    res = frame2im(getframe());
    figure;imshow(res);title('blobs en matriz')

    bw = imbinarize(rgb2gray(res));
    figure;imshow(bw);title('blobs en matriz binarizado')
    
    boxes = regionprops(bw,'Boundingbox');
    figure;imshow(I1);title('bounding boxes')
    for j = 1:size(boxes)
        BB = boxes(j).BoundingBox;
        rectangle('Position', [BB(1),BB(2),BB(3),BB(4)],'EdgeColor','r','LineWidth',1) ;
    end

    %figure,imshow(res);

    %figure
    %imshow(I1);
    %plot(strongPoints);


    %plot(points1);
end