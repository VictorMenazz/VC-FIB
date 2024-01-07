function rois = rawExtractROIs(im, nPoints, pointInfluence)
    if min(size(im, [1, 2])) < 64
        rois = {im};
    else
        im_g = im2gray(im);
        points = detectORBFeatures(im_g);
        strongPoints = selectStrongest(points, nPoints);
        
        [r, c] = size(im_g);
        blobs = false(r, c);
        [cols, rows] = meshgrid(1:c, 1:r);
        for i = 1:size(strongPoints)
            radius = strongPoints.Scale(i) * pointInfluence;
            circle = ((rows - strongPoints.Location(i, 2)).^2 + (cols - strongPoints.Location(i, 1)).^2) <= radius^2;
            blobs = blobs | circle;
        end


        boxes = regionprops(blobs, 'Boundingbox');

        %figure;
        %combined = min(im_g + uint8(blobs*256), 256);
        %imshow(combined);
        %hold on;
        %plot(strongPoints);
    %
        %figure;imshow(im);title('bounding boxes points=' + nPoints)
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
            if width > 0 && height > 0
                rawRoi = imcrop(im, [x, y, width, height]);
                rois{i} = rawRoi;
            else
                disp(['Skipping invalid bounding box at index ' num2str(k)]);
            end
        end
    end
end