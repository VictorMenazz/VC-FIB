function rois = extractROIs(im, nPoints, pointInfluence)
    % Return same image if smaller than 64x64
    if min(size(im, [1, 2])) < 64
        rois = {im};
    else
        im_g = im2gray(im);
        % Detect ORB key points
        points = detectORBFeatures(im_g);
        % Use strongest points
        strongPoints = selectStrongest(points, nPoints);
        
        % Calculate regions of interest based on points zone of influence
        [r, c] = size(im_g);
        blobs = false(r, c);
        [cols, rows] = meshgrid(1:c, 1:r);
        for i = 1:size(strongPoints)
            radius = strongPoints.Scale(i) * pointInfluence;
            circle = ((rows - strongPoints.Location(i, 2)).^2 + (cols - strongPoints.Location(i, 1)).^2) <= radius^2;
            blobs = blobs | circle;
        end

        % Generate bounding boxes of regions of interest
        boxes = regionprops(blobs, 'Boundingbox');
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