%% Introducción
im=imread('flowers.tif');
imshow(im)
impixelinfo

% Separamos las componentes de la imagen
R=im(:,:,1); 
G=im(:,:,2); 
B=im(:,:,3);
figure,imshow(R),title('component R')

mapa=gray(256);

%% Componentes RGB
m_r=mapa.*[1 0 0];

m_g=zeros(256,3);
m_g(:,2)=0:1/255:1;

m_b=mapa.*[0 0 1];

figure,imshow(R),title('Component R'),colormap(m_r), colorbar
figure,imshow(G),title('Component G'),colormap(m_g), colorbar
figure,imshow(B),title('Component B'),colormap(m_b), colorbar

% Reconstruimos la imagen haciendo una concatenación
rgb=cat(3,R,G,B);
figure,imshow(rgb)

%% Función que pasa una foto a color a escala de grises
gris=rgb2gray(im);
figure,imshow(gris),title('imatge gris')

%% Función para generar hsv
im_hsv=rgb2hsv(im);
hue=im_hsv(:,:,1);
saturation=im_hsv(:,:,2);
intensity=im_hsv(:,:,3);
% IMPORTANTE: el cue es cíclico
% El blanco al tener poca saturación su hue puede ser indeterminado?
figure,imshow(hue),title('HUE'),colormap(hsv),colorbar
figure,imshow(saturation),title('SATURATION')
figure,imshow(intensity),title('INTENSITY')

%% Obtener componentes RGB normalizadas
% Normalizamos componente a componente y mostramos la imagen 
r=double(R)./double(R+G+B);
g=double(G)./double(R+G+B);
b=double(B)./double(R+G+B);
normalizada=cat(3,r,g,b);
figure, imshow(normalizada)

%% Normalización de color del espacio HSV
im_hsv=rgb2hsv(im);
hue=im_hsv(:,:,1);
saturation=im_hsv(:,:,2);
% Ponemos la intensidad de todos los pixeles a 0.69
rgb=hsv2rgb(hue,saturation,ones(362,500)*0.69);
figure, imshow(rgb)