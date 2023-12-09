%% Cargamos imagen
im=imread('rabbit.jpg');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

%% Watershed
ee=strel('disk',1);
grad=imsubtract(imdilate(im,ee),im);
figure, ax=axes; imshow(grad,[]), title(ax, 'Gradiente morfológico')
figure, ax=axes; mesh(grad), title(ax, 'Gradiente morfológico en 3D')

% El watershed hace labeling también
segm=watershed(grad);
figure, ax=axes; imshow(segm,[]), title(ax, 'Watershed')

% Sacamos numero de regiones obtenido después de aplicar watershed
max(segm(:))

% Mínimos locales desde donde empieza la inundación
rm=imregionalmin(grad);
figure, ax=axes; imshow(rm), title(ax, 'Pozos')

% PROBLEMA: el watershed sobresegmenta la imagen debido al ruido o pequeñas
% irregularidades de la imagen

%% Watershed con markers de profundidad
% Filtrado de mínimos regionales (Inferiores a 5 de profundidas no los cojas)
rm2=imextendedmin(grad,5);
figure, ax=axes; imshow(rm2), title(ax, 'Pozos profudindat > 5')

% Elimina los mínimos que no estan en rm2
grad2=imimposemin(grad,rm2);

% Otra alternativa - tendría que ser igual que grad2
grad3=imhmin(grad,5);

figure, ax=axes; imshow(grad2), title(ax, 'Grad2')
figure, ax=axes; imshow(grad3), title(ax, 'Grad3')

eti=watershed(grad2);
figure, ax=axes; imshow(eti,[]), title(ax, 'Watershed con markers de profundidad')
colormap colorcube

%% Quitamos pequeñas estructuras
ee=strel('disk',15);
grad4=imclose(grad,ee);
eticl=watershed(grad4);
figure, ax=axes; imshow(eticl,[]), title(ax, 'Watershed con markers de profundidad + close')
colormap colorcube

% Cuantas regiones nos quedan
figure, ax=axes; imshow(grad4,[]), title(ax, 'grad4')
max(eticl(:))
% En el fondo tenemos un montón de pozos que no logramos ver

%% Eliminamos segmentación del fondo
ee=strel('disk',10);
grad4=imclose(grad,ee);
grad5=imhmin(grad4,4);
res=watershed(grad5);
figure, ax=axes; imshow(res,[]), title(ax, 'Watershed con markers de profundidad + close')
colormap colorcube

%% Separación de touching-blobs
im=imread('touchcell.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
td=bwdist(~im);
figure, ax=axes; imshow(td,[]), title(ax, 'Transformada de distancia')
figure, ax=axes; mesh(-td), title(ax, 'Transformada de distancia en 3D')

% Obtenemos el watershed
eti=watershed(-td);
figure, ax=axes; imshow(eti==0), title(ax, 'Watershed')

% Usamos una máscara para poner a 0 justo donde se ha encontrado el agua de
% los dos pozos
res=im;
res(eti==0)=0;
figure, ax=axes; imshow(res), title(ax, 'Blobs separados')

%% Control de calidad de arroces
im=imread('arros.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
ee=strel('disk',20);
th=imtophat(im,ee);
arroz=imbinarize(th,graythresh(th));
figure, ax=axes; imshow(arroz), title(ax, 'Imagen binaria granos de arroz')

% Eliminamos imperfecciones
op=imopen(arroz,strel('disk',2));

% Sacamos transformada de distancia
td=bwdist(~op);
figure, ax=axes; imshow(td,[]), title(ax, 'Transformada de distancia')
figure, ax=axes; mesh(td), title(ax, 'Transformada de distancia en 3D')

% Partimos granos de arroz
eti=watershed(-td);
segm=eti>0;
% Sobresegmentación debido a la forma irregualr de los granos de arroz
figure, ax=axes; imshow(segm&arroz), title(ax, 'Resultado 1 (Malo)')

% No vemos lineas perfectas
figure, ax=axes; imshow(imregionalmax(td)), title(ax, 'Màximos regionales de la transformada de distancia')
figure, ax=axes; mesh(imregionalmax(td)), title(ax, 'Màximos regionales de la transformada de distancia en 3D')

%% Usamos markers para obtener lineas de máximos regionales
% Usamos la altura para coger más máximos regionales
tdh=imhmax(td,2);
% Vemos lineas perfectas
figure, ax=axes; imshow(imregionalmax(tdh)), title(ax, 'Màximos regionales de la transformada de distancia')

eti2=watershed(-tdh);
segm2=eti2>0;
figure, ax=axes; imshow(segm2&arroz), title(ax, 'Resultado final')
figure, ax=axes; imshow(eti2==0), title(ax, 'Watershed')