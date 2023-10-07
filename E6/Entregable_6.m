%% Cargamos la imagen
im=imread('rabbit.jpg');
figure, ax=axes; imshow(im),title(ax,'Imagen original')

%% Obtenir una imatge binària de contorns a partir de la imatge resultat del filtratge laplacià fet a classe . Cal mostrar els passos per zero del laplacià
lap=[0,1,0;1,-4,1;0,1,0];
im_lap=imfilter(double(im),lap);
figure, ax=axes; imshow(im_lap,[]),title(ax,'Laplaciano')
%improfile

%% Buscamos los pasos por cero haciendo uso de bucles
[r,c]=size(im_lap);
im_zero = zeros(size(im_lap));
for i = 1:r-1
    for j = 1:c-1
        if (im_lap(i, j) * im_lap(i+1, j) < 0 || ...
            im_lap(i, j) * im_lap(i, j+1) < 0)
            im_zero(i, j) = 255; % Edge detected
        end
    end
end

figure, ax=axes; imshow(im_zero),title(ax,'Zerocross')

%% Buscamos los pasos por cero de forma matricial
im_zerox_mat = (im_lap(1:r-1,:).*im_lap(2:r,:)) < 0;
im_zeroy_mat = (im_lap(:,1:c-1).*im_lap(:,2:c)) < 0;
im_zero_mat = im_zerox_mat(:,1:c-1) + im_zeroy_mat(1:r-1,:);

figure, ax=axes; imshow(im_zero_mat),title(ax,'Zerocross matricial')

%% Calculamos gradientes y binarizamos
Sy=fspecial('sobel')/4;
Sx=Sy';
im=double(im);
Gx=imfilter(im,Sx);
Gy=imfilter(im,Sy);
mod=sqrt(Gx.^2+Gy.^2);
norm=imbinarize(mod, 20);
figure, ax=axes; imshow(norm),title(ax,'Gradiente con threshold')

%% Resultados
figure, ax=axes; imshow(norm & im_zero),title(ax,'Zerocross con bucles & gradiente');
figure, ax=axes; imshow(norm(1:r-1,1:c-1) & im_zero_mat),title(ax,'Zerocross con operaciones matriciales & gradiente');

%% TRABAJO REALIZADO EN CLASE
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