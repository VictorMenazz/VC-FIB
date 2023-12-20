%% Apple
%% Selección de imágenes de entrenamiento
% Specify the folder containing your images
folderPath = '.\PractFinal\Apple';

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
folderPath = '.\PractFinal\NotApple';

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
    % figure, ax=axes; plot(vis_apple), title(ax, 'Cell 16x16')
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
% Number of images
col = 70;

% Initialize arrays to store feature information
feat_apple = cell(col, 1);  % Use cell array to handle variable feature sizes
labels = zeros(col, 1);  % Initialize labels array

% Loop through each image file
for i = 1:col
    applegrey = rgb2gray(apple_train{1, i});

    % Detección de las keypoints
    kp_apple = detectSIFTFeatures(applegrey);

    % Extract SIFT features
    [feat_ap, kp_apple] = extractFeatures(applegrey, kp_apple);

    % Store features and labels
    feat_apple{i} = feat_ap;

    % Set label based on the condition (e.g., first 35 images are apples)
    if i <= 35
        labels(i) = 1;  % Apple
    else
        labels(i) = 0;  % Not Apple
    end
end

% Find the maximum number of features across all images
maxFeatures = max(cellfun(@(x) size(x, 2), feat_apple));

% Pad feature matrices with NaNs to have the same number of columns
feat_matrix = cell2mat(cellfun(@(x) [x, nan(size(x, 1), maxFeatures - size(x, 2))], feat_apple, 'UniformOutput', false));

% Combine features and labels into a single matrix
kp_train = [feat_matrix, labels];

% Now you can use kp_train for training a classifier
% For example, using a Support Vector Machine (SVM)
svmModel = fitcsvm(kp_train(:, 1:end-1), kp_train(:, end));

% Make predictions (you can use this on the training set or a new set)
predictions = predict(svmModel, kp_train(:, 1:end-1));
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

kp_train=zeros(col,101);
kp_train(:,1:100)=feat_apple;
kp_train(1:35,101)=1; % apple
kp_train(36:70,101)=0; % not apple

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