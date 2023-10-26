%% Cargamos imagen
im=imread('pcb1bin.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

%% Hacemos control de cualidad separando los elementos
%% Cerramos agujeros
ee = strel('square',6);
im_close=imclose(im,ee);
figure, ax=axes; imshow(im_close), title(ax, 'Agujeros cerrados')
figure, ax=axes; imshow(imfuse(im,im_close)), title(ax, 'Agujeros')

%% Detectamos cuadrados
ee = strel('square',16);
ee_dil = strel('disk',1);
sq_aux=imopen(im_close,ee);
squares=imdilate(sq_aux,ee_dil)&im;
figure, ax=axes; imshow(squares), title(ax, 'Cuadrados')

% Restamos los cuadrados
aux=imsubtract(im_close,sq_aux);
figure, ax=axes; imshow(aux), title(ax, 'Imagen Auxiliar -Cuadrados')

%% Detectamos rectangulos
ee = strel('rectangle',[8,35]);
rec_aux=imopen(aux,ee);
rectangles=imdilate(rec_aux,ee_dil)&im;
figure, ax=axes; imshow(rectangles), title(ax, 'Agujeros cerrados')

% Restamos los rectangulos
recs=imdilate(rec_aux,ee_dil)&im_close;
aux2=imsubtract(aux,double(recs));
figure, ax=axes; imshow(aux2), title(ax, 'Imagen Auxiliar -Cuadrados,Rectangulos')

%% Detectamos circulos
ee = strel('disk',8,0);
c_aux=imopen(aux2,ee);
circles=imdilate(c_aux,ee_dil)&im;
figure, ax=axes; imshow(circles), title(ax, 'Circulos')

% Restamos los círculos
aux3=imsubtract(aux2,c_aux);
figure, ax=axes; imshow(aux3), title(ax, 'Imagen Auxiliar -Cuadrados,Rectangulos,Circulos')

%% Detectamos pistas anchas
ee = strel('rectangle',[5,5]);
pis_aux=imopen(aux3,ee);
tracks=imdilate(pis_aux,ee_dil)&im;
figure, ax=axes; imshow(tracks), title(ax, 'Pistas anchas')

% Restamos las pistas anchas
aux4=imsubtract(aux3,pis_aux);
figure, ax=axes; imshow(aux4), title(ax, 'Imagen Auxiliar -Cuadrados,Rectangulos,Circulos,Tracks')

%% Detectamos pistas pequeñas
ee = strel('square',3);
p_aux=imopen(aux4,ee);
small_tracks=imdilate(p_aux,ee_dil)&im;
figure, ax=axes; imshow(small_tracks), title(ax, 'Pistas pequeñas')

% Restamos las pistas anchas
aux5=imsubtract(aux4,p_aux);
figure, ax=axes; imshow(aux5), title(ax, 'Imagen Auxiliar -Cuadrados,Rectangulos,Circulos,Tracks')

%% Pintamos todo en una misma imagen
rgb=zeros(256,256,3);
rgb(:,:,1)=squares+tracks+small_tracks;
rgb(:,:,2)=circles+small_tracks;
rgb(:,:,3)=rectangles+tracks;
figure, ax=axes; imshow(rgb), title(ax, 'Resultado')
figure, ax=axes; mesh(rgb2gray(rgb)), title(ax, 'Resultado')