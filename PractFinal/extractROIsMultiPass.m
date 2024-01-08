function rois = extractROIsMultiPass(im)
    rois = {};
    firstPassRois = extractROIs(im, 300, 15);
    for i = 1:length(firstPassRois)
        firstPassRoi = firstPassRois{i};

        % Use only ROIs of size 64x64 or bigger
        if min(size(firstPassRoi, [1, 2])) > 64
            % Add first pass ROIs to list
            resizedRoi = imresize(firstPassRoi, [256, 256]);
            rois{end+1} = resizedRoi;
        
            % Generate sub ROIs of the first pass ROIs
            secondPassRois = extractROIs(firstPassRoi, 20, 18);
            for j = 1:length(secondPassRois)
                secondPassRoi = secondPassRois{j};
                
                % Add second pass ROIs of size 64x64 or bigger to list
                if min(size(secondPassRoi, [1, 2])) > 64
                    resizedRoi = imresize(secondPassRoi, [256, 256]);
                    rois{end+1} = resizedRoi;
                end
            end
        end
    end
    % Add whole image to list
    rois{end+1} = imresize(im, [256, 256]);
end