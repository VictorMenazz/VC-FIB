%% Cargamos imagen
im=imread('airplane.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

%% Binarizamos imagen por umbral fijo
imbin=imbinarize(im, 0.3);
figure, ax=axes; imshow(imbin), title(ax, 'Imagen binarizada')
% No suele funcionar bien por la distribución de grises

%% Mostramos histograma
figure, ax=axes; imhist(im), title(ax, 'Histograma de la imagen')
% No es bimodal y no es trivial conseguirlo

%% Otsu thresholding
% Encontramos umbral óptimo por el método de Otsu
th=graythresh(im);
bw=imbinarize(im,th);
figure, ax=axes; imshow(bw), title(ax, 'Imagen binarizada por Otsu')

%% Moving averages
im=imread('textsheet.jpg');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

% Generamos imagen promedio
kernel=1/400*ones(20,20);
improm=imfilter(im,kernel);
figure, ax=axes; imshow(improm), title(ax, 'Imagen promedio')

% Comparamos con un umbral de comparación
k=30;
res=im > improm - k;
figure, ax=axes; imshow(res), title(ax, 'Imagen resultado')

%% Labelling
im=imread('arros.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
bw=im>105;
figure, ax=axes; imshow(bw), title(ax, 'Imagen binarizada con umbral=105')

% Queremos una binarización más exacta

%% Aplicamos top hat
% Cogemos el fondo
ee=strel('disk',20);
fondo=imopen(im,ee);
figure, ax=axes; imshow(fondo), title(ax, 'Fondo de la imagen')
figure, ax=axes; mesh(fondo), title(ax, 'Fondo de la imagen en 3d')

% Quitamos el fondo
arroz=imsubtract(im,fondo);
figure, ax=axes; imshow(arroz), title(ax, 'Granos de arroz')

% Binarizamos imagen
th=graythresh(arroz);
bw2=imbinarize(arroz,th);
figure, ax=axes; imshow(bw2), title(ax, 'Imagen binarizada con top hat')

%% Quitamos granos de arroz del borde
mark=bw2;
mark(2:end-1,2:end-1)=0;

% Obtenemos los arroces
bordes=imreconstruct(mark,bw2);
figure, ax=axes; imshow(bordes), title(ax, 'Arroz de los bordes')

res=imsubtract(bw2,bordes);
figure, ax=axes; imshow(res), title(ax, 'Imagen limpiando bordes')

%% Etiquetamos
[eti,num] = bwlabel(res,4);
figure, ax=axes; imshow(eti,[]), title(ax, 'Imagen etiquetada')
colormap colorcube

%% Sacamos propiedades
Datos=regionprops(eti,'all');

% Extraemos el área del elemento 50
area50=Datos(50).Area

% Generamos vector con todas las áreas de los granos de arroz
areas=[Datos.Area];

% Qué grano de arroz es el más grande
max_area=max(areas)

% Histograma
figure, ax=axes; hist(areas,20), title(ax, 'Áreas')

%% Obtenemos grano de arroz más grande
% Sacamos la etiqueta
ganso=find(areas==365)

% Binarizamos una imagen con solo ese grano
bw3=(eti==ganso);
figure, ax=axes; imshow(bw3), title(ax, 'Grano de arroz más grande')