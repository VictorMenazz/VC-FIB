%% Creación diferentes modelos
close all;

%folders = ["PractFinal\Apple" "PractFinal\BLACKBERRY" "PractFinal\CiscoSystems" "PractFinal\DaewooElectronics" "PractFinal\hp" "PractFinal\IBM" "PractFinal\Intel" "PractFinal\motorola"];
folders = ["PractFinal\Motorola" "PractFinal\NotMotorola"];
features = [];

cellSize = 64;

for i = 1:size(folders,2)
    imageFiles = dir(fullfile(folders(i), '*.jpg'));
    nFiles = size(imageFiles);
    nFeat = size(features,1);
    for j = 1:nFiles
        featIdx = nFeat + j;
        path = fullfile(folders(i), imageFiles(j).name);
        im = imread(path);
        im_d = double(rgb2gray(im));
        %figure; imshow(im_d, []);
        feats = extractHOGFeatures(im_d,'CellSize',[cellSize, cellSize]);

        %if (i == 3)
            %figure; imshow(im, []);
        %end

        im_g = rgb2gray(im);
        LBPfeats = extractLBPFeatures(im_g);
        % sFeats = size(feats,2);
        % s1Feats = size(LBPfeats,2);
        % features(featIdx,1:sFeats) = feats;
        % features(featIdx,sFeats+1:s1Feats) = LBPfeats;
        % features(featIdx,s1Feats+1) = i;
        combinedFeats = [feats, LBPfeats];
        combinedFeats(end+1) = i;
        sCombFeats=size(combinedFeats,2);
        features(featIdx, 1:sCombFeats) = combinedFeats;
    end
end

%%

% Perform linear discriminant analysis
ldaModel_apple = fitcdiscr(features(:, 1:end-1), features(:, end), 'discrimType', 'pseudoLinear');

% Predict class labels for the training data
predictedLabels = predict(ldaModel_apple, features(:, 1:end-1));

svmModel = fitcecoc(features(:, 1:end-1), features(:, end));
%for multiclass --> fitcecoc  fitcsvm

% Make predictions (you can use this on the training set or a new set)
predictions = predict(svmModel, features(:, 1:end-1));

testdata=[];
imageFiles = dir(fullfile("PractFinal\extracted_ROIs6", '*.png'));
nFiles = size(imageFiles);
nFeat = size(testdata,1);
for j = 1:nFiles
    featIdx = nFeat + j;
    path = fullfile("PractFinal\extracted_ROIs6", imageFiles(j).name);
    im = imread(path);
    im_d = double(im);
    [feats, vis] = extractHOGFeatures(im_d,'CellSize',[cellSize, cellSize]);
    figure, ax=axes; plot(vis), title(ax, "HOG " + j);
    figure, imshow(im); title(j);
    %im_g = rgb2gray(im);
    LBPfeats = extractLBPFeatures(im);
    % s1Feats = size(LBPfeats,2);  
    % sFeats = size(feats,2);
    % testdata(featIdx,1:sFeats) = feats;
    % testdata(featIdx,sFeats+1:s1Feats) = LBPfeats;
    combinedFeats = [feats, LBPfeats];
    sCombFeats=size(combinedFeats,2);
    testdata(featIdx, 1:sCombFeats) = combinedFeats;
end

% Predict class labels for the training data
[predictedLabelsTEST, posterior] = predict(ldaModel_apple, testdata);
[predictsmv, posteriorsvm] = predict(svmModel, testdata);

% Extract the coefficients of the linear decision boundary
coefficients = ldaModel_apple.Coeffs(1, 2).Linear;

%% Dirección de los gradientes
hist=zeros(col,256);
for i = 1:col
    im=double(apple_train{1,i});
    sob=fspecial('sobel')/4;
    Gx=imfilter(im,sob);
    Gy=imfilter(im,sob');
    dir=atan2(Gy,Gx);
    %Creamos imagen entre 0 y 254 para luego usar el 255 para los pixeles con
    %gradiente que no nos interesan
    dir2=uint8(254*(dir+pi)/2/pi);
    % figure, ax=axes; imshow(dir2), title(ax, 'Imagen dirección del gradiente')
    % colormap hsv
    % colorbar
    
    mod=sqrt(Gx.^2+Gy.^2);
    mask=mod>40;
    
    dir3=dir2;
    dir3(~mask)=255;
    % figure, ax=axes; imshow(dir3, []), title(ax, 'Dirección de los gradientes importantes')
    % colormap hsv
    % colorbar
    
    hist(i,:)=imhist(dir3);
    % figure, ax=axes; plot(h2(1:254)), title(ax, 'Histograma de direcciones limpio (Histograma de orientaciones)')
end

hist_train=zeros(col,257);
hist_train(:,1:256)=hist;
hist_train(1:35,257)=1; % apple
hist_train(36:70,257)=0; % not apple

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% NOT USING
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Probamos histogramas de colores
Nbins=16;
apple1=imread('Apple/2.jpg');
h1=histogram_full(apple1, Nbins);
%% CORNERS
for i = 1:col
    applegrey=rgb2gray(apple_train{1,i});
    corners = detectHarrisFeatures(applegrey);
    [features,valid_corners] = extractFeatures(applegrey,corners);
end
%% Circunferencias
% Sacamos el contorno
cont=edge(apple1grey,'canny');
figure, ax=axes; imshow(cont), title(ax, 'Contornos de canny')

% Calculamos circunferencias más repetidas
[files, cols]=find(cont);
[rim,cim]=size(apple1grey);
t_hough=zeros(size(apple1grey));
for i =1:size(files)
    fila=files(i);
    col=cols(i);
    for r = 5:70
        for a = max(fila-r,1):min(fila+r,rim)
            b = round(-sqrt(r^2 - (fila-a)^2) + col); % raiz cuadrada negativa
            if (b >= 1 && b <= cim)
                t_hough(a,b) = t_hough(a,b) + 1;
            end
            b = round(sqrt(r^2 - (fila-a)^2) + col); % raiz cuadrara positiva 
            if (b >= 1 && b <= cim)
                t_hough(a,b) = t_hough(a,b) + 1;
            end
        end
    end
end

figure, ax=axes; mesh(t_hough), title(ax, 'Transformada de Hough')
[cy,cx]=find(t_hough==max(t_hough(:)));
figure, ax=axes; imshow(apple1grey), title(ax, 'Circunferencia más repetida')
hold on
viscircles([cx,cy],58,'Edgecolor','g');

%% Declaración de funciones
function histo = histo2D_double(im,NBins)
    histo = zeros(NBins,NBins);
    [rows, cols, k] = size(im);
    for i = 1:rows 
        for j = 1:cols
            r = floor(im(i,j,1)*(NBins-1)) + 1; % + 1 por si es puramente negro
            g = floor(im(i,j,2)*(NBins-1)) + 1;
            histo(r,g) = histo(r,g) + 1;
        end
    end
    histo = histo ./(rows*cols);
end

function histo_full = histogram_full(im, Nbins)
    im=double(im);
    im=double(im)./(im(:,:,1)+im(:,:,2)+im(:,:,3)+1);
    figure, ax=axes; imshow(im), title(ax, 'Imagen normalizada')
    histo_full=histo2D_double(im,Nbins);
    histo_full=imgaussfilt(histo_full,1);
end