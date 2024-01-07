function rois = extractROIs(im)
    im_g = im2gray(im);
    points = detectORBFeatures(im_g);
    strongPoints = selectStrongest(points, 300);
    
    [r, c] = size(im);
    blobs = false(r, c);
    [cols, rows] = meshgrid(1:c, 1:r);
    for i = 1:size(strongPoints)
        radius = strongPoints.Scale(i) * 15;
        circle = ((rows - strongPoints.Location(i, 2)).^2 + (cols - strongPoints.Location(i, 1)).^2) <= radius^2;
        blobs = blobs | circle;
    end
    
    %figure;
    %combined = min(I1 + uint8(res*256), 256);
    %imshow(combined);
    %hold on;
    %plot(strongPoints);

    boxes = regionprops(blobs, 'Boundingbox');
    %figure;imshow(im);title('bounding boxes')
    %for j = 1:size(boxes)
    %    BB = boxes(j).BoundingBox;
    %    rectangle('Position', [BB(1),BB(2),BB(3),BB(4)],'EdgeColor','r','LineWidth',1) ;
    %end

    rois = {};
    
    for i = 1:length(boxes)
        % Extract ROI using bounding box
        BB = boxes(i).BoundingBox;
        x = BB(1);
        y = BB(2);
        width = BB(3);
        height = BB(4);
        
        % Ensure the bounding box stays within image boundaries
        x = max(1, x);
        y = max(1, y);
        width = min(width, size(im, 2) - x);
        height = min(height, size(im, 1) - y);
    
       % Extract ROI
        if (min(width,height) > 75)
            % Extract ROI
            rawRoi = imcrop(im, [x, y, width, height]);
            resizedRoi = imresize(rawRoi, [256, 256]);
            rois{i} = resizedRoi;
        elseif width > 0 && height > 0
            rawRoi = imcrop(im, [x, y, width, height]);
           % outputFileName = fullfile(outputFolder, ['ROI_' num2str(i) '.png']);
            %imwrite(rawRoi, outputFileName);
        else
            disp(['Skipping invalid bounding box at index ' num2str(i)]);
        end
    end
end