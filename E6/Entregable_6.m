%% Cargamos la imagen
im=imread('rabbit.jpg');
imshow(im)

lap=[0,1,0;1,-4,1;0,1,0];
im_lap=imfilter(double(im),lap);
figure, ax=axes; imshow(im_lap,[]),title(ax,'Laplaciano')
improfile

%hay que buscar los pasos por cero de esa imagen con la segunda derivada
%para sacar bien el contorno. Sacamos el filtro de paso por cero y lo
%combinamos con técnicas de gradiente.

%% Calculamos la Derivada de Gaussiano
aux=fspecial('gaussian',5,1);
dog=aux(1:3,:)-aux(3:5,:);
%Hacemos el filtraje
res=imfilter(double(im),dog);
figure, ax=axes; imshow(res,[]),title(ax,'DoG')
%Componente y
resy=imfilter(double(im),dog');
figure, ax=axes; imshow(res,[]),title(ax,'DoG componente x')

%% Calculamos la Laplaciana de Gaussiano
log=fspecial('log');
imlog=imfilter(double(im),log);
figure, ax=axes; imshow(imlog,[]),title(ax,'LoG')

%% Canny (jugamos con los thresholds)
cont=edge(im,'canny',[0.1 0.12],1);
figure, ax=axes; imshow(cont,[]),title(ax,'Canny mejor')

cont=edge(im,'canny',[0.2 0.8],7);
figure, ax=axes; imshow(cont,[]),title(ax,'Canny silueta')

%% Filtros pasa bajos
im=double(im);
fpb=imfilter(im,aux);
figure, ax=axes; imshow(fpb,[]),title(ax,'Filtrado Gaussiano')
figure, ax=axes; imshow(imsubtract(im,fpb),[]),title(ax,'Filtrado Gaussiano')