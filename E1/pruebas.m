%% Sección 1: comandos básicos
%leer imagen y almacenarla en una variable
im=imread('Floppy.bmp');

%ver filas y columnas y almacenar el valo en el nombre de las dos
%variables
[files, cols] = size(im)

%ver valor uint de una posición de la matriz
im(76,65) 

 %de varias posiciones a la vez
im(50:54,67:74)

%% Mostrar imagen
%ver imagen
imshow(im) 

%darle titulo a una imagen para cuando se trabaja con más de una a la vez
title('imatge original');

%crear panel de información de una imagen
impixelinfo;

%% Imagen con heatmap
%ver heatmap de la imagen
colormap jet;
colorbar;

%ver variación de grises en una sección seleccionada de la imagen
improfile;

%% Composición de imagenes
figure
subplot(1,2,1); imshow(im); title('original')
subplot(1,2,2); imshow(255-im); title('negatiu')

figure, surf(im);
figure, mesh(im);

%% Cómo cerrar archivos y borrar la caché de variables
close all;
clear all;

%% Generar imagen aleatoria
B=rand(256)*1000;
imshow(B), title('imatge random')
impixelinfo;

%% Representar la imagen con el valor mínimo 0 y el máximo 1000
figure, imshow(B, [0, 1000])

%% Coge el máximo y mínimo que hay en la imagen
%Tiene que ser la misma imagen que la mostrada con el comando anterior
figure, imshow(B, [])