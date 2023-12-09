%% Cargamos imagen
im=imread('peppers.png');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

%% Preparamos zona de trabajo
[files, cols, chans]=size(im);
vect=reshape(double(im),files*cols,3);
figure, ax=axes; scatter3(vect(:,1),vect(:,2),vect(:,3),1);
xlabel(ax,'R');ylabel(ax,'G');zlabel(ax,'B');
title('feature space')

%% Aplicamos k-means 
K=2;
[cluster_idx, cluster_ctr]=kmeans(vect,K,'Distance','cityblock');

%% Creamos una imagen con el resultado
eti=reshape(cluster_idx,files,cols);
figure, ax=axes; imshow(eti,[]), title(ax, 'Segmentación por RGB K=2')
colormap prism

%% Probamos con K=3
K=3;
[cluster_idx, cluster_ctr]=kmeans(vect,K,'Distance','cityblock');
eti=reshape(cluster_idx,files,cols);
figure, ax=axes; imshow(eti,[]), title(ax, 'Segmentación por RGB K=3')
colormap prism

%% Segmentación por HSV
hsv=rgb2hsv(im);
hs=hsv(:,:,1:2);
vect2=reshape(hs,files*cols,2);

% Usamos 2 clases para aplicar kmeans
K=2;
[cluster_idx, cluster_ctr]=kmeans(vect2,K,'Distance','cityblock');
eti=reshape(cluster_idx,files,cols);
figure, ax=axes; imshow(eti,[]), title(ax, 'Segmentación por HS')
colormap prism

%% Al ser el hue circular no funciona bien
figure, ax=axes;scatter(vect2(:,1),vect2(:,2),1);
xlabel(ax,'hue');ylabel(ax,'saturation');
title(ax,'hue-sat space');


%% Para evitar trabajr con aritmética cíclica
% saturación * sinus(hue) y saturación * cosinus(hue)
hue=hsv(:,:,1);
sat=hsv(:,:,2);
aux=zeros(files,cols,2);
aux(:,:,1)=sat.*sin(hue);
aux(:,:,2)=sat.*cos(hue);
vect3=reshape(aux,files*cols,2);

% Usamos 2 clases para aplicar kmeans
K=2;
[cluster_idx, cluster_ctr]=kmeans(vect3,K,'Distance','cityblock');
eti=reshape(cluster_idx,files,cols);
figure, ax=axes; imshow(eti,[]), title(ax, 'Segmentación por Sin y Cos de HUE')
colormap prism

figure, ax=axes;scatter(vect3(:,1),vect3(:,2),1);
xlabel(ax,'hue');ylabel(ax,'saturation');
title(ax,'hue-sat space');

%% Control de cualidad de los granos de café
im=imread('cafe.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

bw=imbinarize(im,graythresh(im));
figure, ax=axes; imshow(bw), title(ax, 'Imagen binaria')

eti=bwlabel(~bw);
figure, ax=axes; imshow(eti,[]), title(ax, 'Imagen etiquetada')
colormap colorcube
% Observamos un resultado que no nos sirve para después sacar
% características

%% Separamos los granos de café
% Eliminamos imperfecciones
op=imopen(~bw,strel('disk',2));
figure, ax=axes; imshow(op), title(ax, 'Eliminamos imperfecciones')
% Sacamos transformada de distancia
td=bwdist(~op);
% Usamos markers para obtener lineas de máximos regionales
% Usamos la altura para coger más máximos regionales
tdh=imhmax(td,2);
% Vemos lineas perfectas
figure, ax=axes; imshow(imregionalmax(tdh)), title(ax, 'Màximos regionales de la transformada de distancia')

eti2=watershed(-tdh);
segm2=eti2>0;
figure, ax=axes; imshow(segm2&op), title(ax, 'Resultado final')
figure, ax=axes; imshow(eti2==0), title(ax, 'Watershed')

%% Reetiquetamos
eti=bwlabel(segm2&(~bw));
figure, ax=axes; imshow(eti,[]), title(ax, 'Imagen etiquetada')
colormap colorcube