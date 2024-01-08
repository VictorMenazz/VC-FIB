%% Selección de imágenes de entrenamiento

%folders = ["Apple" "BLACKBERRY" "Cisco Systems" "Daewoo Electronics" "hp" "IBM" "Intel" "motorola"];
folders = ["PractFinal\Apple" "PractFinal\NotApple"];
features = [];

for i = 1:size(folders,2)
    imageFiles = dir(fullfile(folders(i), '*.jpg'));
    nFiles = size(imageFiles);
    nFeat = size(features,1);
    for j = 1:nFiles
        featIdx = nFeat + j;
        path = fullfile(folders(i), imageFiles(j).name);
        im = imread(path);
        im = double(im);
        feats = extractHOGFeatures(im,'CellSize',[64,64]);
        %feats = extractLBPFeatures(rgb2gray(im));
        %im = rgb2gray(im);
        %points = detectSURFFeatures(im);
        %strongPoints = selectStrongest(points, 5);
        %feats = extractFeatures(im, strongPoints);
        %feats = feats(:)';

        sFeats = size(feats,2);

        features(featIdx,1:sFeats) = feats;
        features(featIdx,sFeats) = i;
        %features(featIdx,321) = i;
    end
end
%%


load fisheriris;
X = features(:,1:end-1);
Y = features(:,end-1);

% Create a neural network
hiddenLayerSize = 10;

% Split the data into training and testing sets
rng('default'); % For reproducibility
splitRatio = 0.7; % 70% training, 30% testing
cv = cvpartition(size(X, 1), 'HoldOut', splitRatio);

% Split the data into training and testing sets
XTrain = X(cv.training, :);
YTrain = grp2idx(Y(cv.training));

XTest = X(cv.test, :);
YTest = grp2idx(Y(cv.test));

% Train the neural network
net = fitcnet(XTrain, YTrain, 'Standardize', true);

% Make predictions on the test set
YPred = predict(net, XTest);

% Check the confidence level for a given input (example)
inputExample = XTest(:, 1);
figure,plot(YPred(:, 1));
confidenceLevel = max(YPred(:, 1)); % Assuming binary classification
disp(['Confidence level: ', num2str(confidenceLevel)]);

% You can also use the 'sim' function for newer MATLAB versions
% YPred = sim(net, XTest);


%%
% Specify the folder containing your images
folderPath = 'Apple';

% Get a list of all image files in the folder
imageFiles = dir(fullfile(folderPath, '*.jpg'));  % Change '*.jpg' to the desired file extension

% Initialize a cell array to store the images
apple = cell(1, numel(imageFiles));

% Loop through each image file and read the image
for i = 1:numel(imageFiles)
    % Build the full file path
    imagePath = fullfile(folderPath, imageFiles(i).name);
    
    % Read the image
    img = imread(imagePath);
    
    % Store the image in the cell array
    apple{i} = img;
end

% Specify the folder containing your images
folderPath = 'NotApple';

% Get a list of all image files in the folder
imageFiles = dir(fullfile(folderPath, '*.jpg'));  % Change '*.jpg' to the desired file extension

% Initialize a cell array to store the images
not_apple = cell(1, numel(imageFiles));

% Loop through each image file and read the image
for i = 1:numel(imageFiles)
    % Build the full file path
    imagePath = fullfile(folderPath, imageFiles(i).name);
    
    % Read the image
    img = imread(imagePath);
    
    % Store the image in the cell array
    not_apple{i} = img;
end

apple_train={apple{1,:},  not_apple{1,:}};

%% HOGs
[rows, col] = size(apple_train);
hogs=zeros(col,324);
for i = 1:col
    im=double(apple_train{1,i});
    [hogs(i,:),vis_apple]=extractHOGFeatures(im,'CellSize',[64,64]);
    %figure, ax=axes; plot(vis_apple), title(ax, 'Cell 16x16')
end

train=zeros(col,325);
train(:,1:324)=hogs;
train(1:35,325)=1; % apple
train(36:70,325)=0; % not apple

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
%% Keypoints
feat_apple=[];
for i = 1:col
    applegrey=rgb2gray(apple_train{1,i});

    % Detección de las keypoints
    kp_apple=detectSIFTFeatures(applegrey);
    % figure, ax=axes; imshow(applegrey), title(ax, '100 keypoints')
    % hold on
    % plot(selectStrongest(kp_apple(i),100))

    [feat_ap, kp_apple]=extractFeatures(applegrey, kp_apple);
    feat_apple=[feat_apple; feat_ap];
end

kp_train=zeros(col,325);
kp_train(:,1:324)=hogs;
kp_train(1:35,325)=1; % apple
kp_train(36:70,325)=0; % not apple

%% CORNERS
corners = detectHarrisFeatures(im);
[features,valid_corners] = extractFeatures(im,corners);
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