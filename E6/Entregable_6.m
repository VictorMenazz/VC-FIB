%% Cargamos la imagen
im=imread('rabbit.jpg');
imshow(im)

lap=[0,1,0;1,-4,1;0,1,0];
im_lap=imfilter(double(im),lap);
figure, ax=axes; imshow(im_lap,[]),title(ax,'Laplaciano')
%improfile


[r,c]=size(im_lap);
im_zeroy = zeros(size(im_lap));
for i = 1:r
    for j = 1:(c-1)
        im_zeroy(i, j) = (im_lap(i,j)*im_lap(i,j+1) < 0);
    end
end
im_zerox = zeros(size(im_lap));
for j = 1:c
    for i = 1:(r-1)
        im_zerox(i, j) = (im_lap(i,j)*im_lap(i+1,j) < 0);
    end
end


figure, ax=axes; imshow(im_zerox + im_zeroy),title(ax,'Zerocross')

im_zerox_mat = (im_lap(1:r-1,:).*im_lap(2:r,:)) < 0;
im_zeroy_mat = (im_lap(:,1:c-1).*im_lap(:,2:c)) < 0;
im_zero_mat = im_zerox_mat(:,1:c-1) + im_zeroy_mat(1:r-1,:);

figure, ax=axes; imshow(im_zero_mat),title(ax,'Zerocross matricial')

Sy=fspecial('sobel')/4;
Sx=Sy';
im=double(im);
Gx=imfilter(im,Sx);
Gy=imfilter(im,Sy);
mod=sqrt(Gx.^2+Gy.^2);
norm=imbinarize(mod, 20);
figure, ax=axes; imshow(norm),title(ax,'gradiente con threshold')

figure, ax=axes; imshow(norm(1:r-1,1:c-1) & im_zero_mat),title(ax,'zerocross & gradiente');



%hay que buscar los pasos por cero de esa imagen con la segunda derivada
%para sacar bien el contorno. Sacamos el filtro de paso por cero y lo
%combinamos con técnicas de gradiente.

%% Calculamos la Derivada de Gaussiano
aux=fspecial('gaussian',5,1);
dog=aux(1:3,:)-aux(3:5,:);
%Hacemos el filtraje
res=imfilter(double(im),dog);
figure, ax=axes; imshow(res,[]),title(ax,'DoG componente x')
%Componente y
resy=imfilter(double(im),dog');
figure, ax=axes; imshow(resy,[]),title(ax,'DoG componente y')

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