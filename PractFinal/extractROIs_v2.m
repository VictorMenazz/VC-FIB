function rois = extractROIs_v2(im)
    rois = {};
    firstPassRois = rawExtractROIs(im, 300, 15);
    for i = 1:length(firstPassRois)
        firstPassRoi = firstPassRois{i};

        if min(size(firstPassRoi, [1, 2])) > 64
            resizedRoi = imresize(firstPassRoi, [256, 256]);
            rois{end+1} = resizedRoi;
        
            secondPassRois = rawExtractROIs(firstPassRoi, 20, 18);
            for j = 1:length(secondPassRois)
                secondPassRoi = secondPassRois{j};
                
                if min(size(secondPassRoi, [1, 2])) > 64
                    resizedRoi = imresize(secondPassRoi, [256, 256]);
                    rois{end+1} = resizedRoi;
                end
            end
        end
    end
    rois{end+1} = imresize(im, [256, 256]);
end