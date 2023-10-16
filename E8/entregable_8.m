%% Creamos imágenes
im=false(128);
im(64,:)=1;
im(:,64)=1;
figure, ax=axes; imshow(im),title(ax, 'Imagen Original')

%% Dilatamos imagen
ee=[1,1,1];

[r,c]=size(im);
[er,ec]=size(ee);
her=(er-1)/2; hec=(ec-1)/2;
res=zeros(r-her*2,c-hec*2);
for i = (her+1):(r-her)
    for j = (hec+1):(c-hec)
        sub = im(i-her:i+her,j-hec:j+hec);
        a = sub & ee;
        res(i-her,j-hec)=max(max(a));
    end
end
figure, ax=axes; imshow(res),title(ax, 'Imagen Dilatada')  

%% Dilatación profe
im_dil_prof=zeros(128);
im_dil_prof(:,2:end-1)=im(:,2:end-1)|im(:,1:end-2)|im(:,3:end);
figure, ax=axes; imshow(im_dil_prof),title(ax, 'Imagen Dilatada Profesor')

%% Cargamos imagen
im=imread('blob.tif');
figure, ax=axes; imshow(im),title(ax, 'Imagen Original')

%% Dilatación definiendo un elemento estructural
ee=[1,1,1;1,1,1;1,1,1];
dil=imdilate(im,ee);
figure, ax=axes; imshow(dil),title(ax, 'Imagen Dilatada')

%% Dilatación con un disco definido con el radio
ee=strel('disk',5);
dil=imdilate(im,ee);
figure, ax=axes; imshow(dil),title(ax, 'Imagen Dilatada con radio 5')

%% Erosión con un disco definido con el radio
ero=imerode(im,ee);
figure, ax=axes; imshow(ero),title(ax, 'Imagen Erosionada con radio 5')

%% Usamos erosión y dilatación para sacar contorno de la imagen
im=imread('blob3.tif');
figure, ax=axes; imshow(im),title(ax, 'Imagen Original')

ee=strel('disk',1);
dil=imdilate(im,ee);
ero=imerode(im,ee);

% Contorno externo
ce=imsubtract(dil,im);
figure, ax=axes; imshow(ce),title(ax, 'Contorno externo')

% Contorno interno
ci=imsubtract(im,ero);
figure, ax=axes; imshow(ci),title(ax, 'Contorno interno')

%% Mostramos los dos contornos fusionados
cd=imfuse(ci,ce);
figure, ax=axes; imshow(cd),title(ax, 'Contorno interno y externo')


%% Transformada de distancia
im=imread('touchcell.tif');
figure, ax=axes; imshow(im),title(ax, 'Imagen Original')

%Sumamos la imagen original con la imagen erusionada
tdist=double(im);
ero=imerode(im,ee);
tdist=tdist+ero;
figure, ax=axes; imshow(tdist,[]),title(ax, 'Resultado temporal')

while(any(ero(:)))
    ero=imerode(ero,ee);
    tdist=tdist+ero;
end
figure, ax=axes; imshow(tdist,[]),title(ax, 'Resultado Final')
figure, ax=axes; mesh(tdist),title(ax, 'Transformada de distancia con elemento estructural')

Tdist2=bwdist(~im,'euclidean');
figure, ax=axes; mesh(Tdist2),title(ax, 'Transformada de distancia con metrica euclidea')