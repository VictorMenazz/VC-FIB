function features = extractHOGLBPFeatures(im)
    cellSize = 64;
    im_g = rgb2gray(im);
    im_d = double(rgb2gray(im));
    HOGfeats = extractHOGFeatures(im_d,'CellSize',[cellSize, cellSize]);
    %LBPfeats = extractLBPFeatures(im_g,'CellSize',[cellSize, cellSize],'Upright',false);
    %LBPfeats = extractLBPFeatures(im_g);
    %features = [HOGfeats, LBPfeats];
    features = HOGfeats;
end