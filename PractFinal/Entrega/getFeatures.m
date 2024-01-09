function features = getFeatures(im)
    cellSize = 64;
    im_g = rgb2gray(im);
    im_d = double(im_g);
    
    HOGfeats = extractHOGFeatures(im_d,'CellSize',[cellSize, cellSize]);
    features = HOGfeats;
end

%%%%%%%%%%%%%% OTHER USED FEATURES %%%%%%%%%%%%%%

%%% HOG with parameters %%%

%   HOGfeats = extractHOGFeatures(im_d,'CellSize',[cellSize, cellSize],'BlockSize',[1 1], ...
%                            'NumBins',9,'BlockOverlap',[0 0]);
%   features = HOGfeats;

%%% LBP %%%

%   LBPfeats = extractLBPFeatures(im_g,'CellSize',[cellSize, cellSize],'Upright',false);
%   features = [HOGfeats, LBPfeats];

%%% Histogram HSV %%%

%   % Convert the image to the LAB color space
%   im_lab = rgb2lab(im);
%   
%   % Extract color histogram features from each channel (L, A, B)
%   histL = imhist(im_lab(:,:,1))';
%   histA = imhist(im_lab(:,:,2))';
%   histB = imhist(im_lab(:,:,3))';
%   
%   % Concatenate HOG and color histogram features
%   features = [HOGfeats, histL, histA, histB];

%%% Histogram LPA %%%

%   % Compute histograms for HSV
%   im_hsv = rgb2hsv(im);
%   hHist = imhist(im_hsv(:, :, 1));  % Hue histogram
%   sHist = imhist(im_hsv(:, :, 2));  % Saturation histogram
%   vHist = imhist(im_hsv(:, :, 3));  % Value (brightness) histogram
%   hHist = hHist / sum(hHist);
%   sHist = sHist / sum(sHist);
%   vHist = vHist / sum(vHist);
%   HSVfeats = [hHist; sHist; vHist];
%   features = [HOGfeats, HSVfeats.'];
