%% Cargamos imágenes
im=imread("n2538.tif");
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

%% Pruebas con escala de grises
ee=strel('disk', 3);
dil=imdilate(im,ee);
figure, ax=axes; imshow(dil), title(ax, 'Imagen dilatada')
ero=imerode(im,ee);
figure, ax=axes; imshow(ero), title(ax, 'Imagen erosionada')
op=imopen(im,ee);
figure, ax=axes; imshow(op), title(ax, 'Imagen aplicado open')
cl=imclose(im,ee);
figure, ax=axes; imshow(cl), title(ax, 'Imagen aplicado close')

%% Filtramos rallas de la siguiente imagen multinivel
im=imread("Birds.tif");
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
% Aplicamos open primero para eliminar rayas blancas
ee=strel('square',3);
op=imopen(im,ee);
figure, ax=axes; imshow(op), title(ax, 'Imagen después de aplicar open')
% Aplicamos close para eliminar rayas negras
cl=imclose(op,ee);
figure, ax=axes; imshow(cl), title(ax, 'Imagen después de aplicar close')

%% Extraer contornos multinivel
im=imread("danaus.tif");
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
ee=strel('disk',1);

dil=imdilate(im,ee);
figure, ax=axes; imshow(dil), title(ax, 'Imagen dilatada')
ero=imerode(im,ee);
figure, ax=axes; imshow(ero), title(ax, 'Imagen erosionada')
edge=imsubtract(dil,ero);
figure, ax=axes; imshow(edge), title(ax, 'Contorno doble')
figure, ax=axes; mesh(edge), title(ax, 'Contorno doble en 3D')

%% Recontrucción multinivel
im=imread("nshadow.tif");
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
ee=strel('disk',5);
% Cogemos el fondo
op=imopen(im,ee);
figure, ax=axes; imshow(op), title(ax, 'Imagen después de aplicar open')
% Restamos la orginal con el fondo
res=imsubtract(im,op);
figure, ax=axes; imshow(res,[]), title(ax, 'Residuo')
% Observamos todo el contraste que hemos logrado
figure, ax=axes; imhist(res), title(ax, 'Residuo')
figure, ax=axes; imhist(im), title(ax, 'Imagen original')

%% Ejercicio de residuos
im=imread("r4x2_256.tif");
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
% Encontrar los defectos de la imagen
ee=strel('rectangle',[50,1]);
cl=imclose(im,ee);
figure, ax=axes; imshow(cl), title(ax, 'Imagen después del close')
op=imopen(cl,ee);
figure, ax=axes; imshow(op), title(ax, 'Imagen con pista perfecta')

res=imsubtract(double(im),double(op));
res=abs(res);
figure, ax=axes; imshow(res,[]), title(ax, 'Imagen con los defectos y ruido')

% Binarizamos para obtener resultados más claros.
def=imbinarize(res/max(max(res)),0.4);
figure, ax=axes; imshow(imfuse(im,def)), title(ax, 'Imagen con los defectos resaltados')

%% Elimnación de núcleos de los bordes y núcleos más uniformes
im=imread("bloodcells.tif");
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
mark=im;
mark(2:end-1,2:end-1)=0;
figure, ax=axes; imshow(mark), title(ax, 'Imagen de marcas')
% Rellenamos los agujeros de los nucleos
rec=imreconstruct(mark,im);
figure, ax=axes; imshow(rec), title(ax, 'Cierre de agujeros')

nrec=imcomplement(rec);
mark=nrec;
mark(2:end-1,2:end-1)=0;
figure, ax=axes; imshow(mark), title(ax, 'Imagen de marcas')
rec2=imreconstruct(mark,nrec);
figure, ax=axes; imshow(rec2), title(ax, 'Resalto núcleos bordes')

% Eliminamos núcleos de los bordes
res=double(imsubtract(nrec,rec2));
figure, ax=axes; imshow(res,[]), title(ax, 'Resultado')

% Resaltamos núcleos binarizando
res_bin=imbinarize(res/max(max(res)),0.2);
figure, ax=axes; imshow(res_bin), title(ax, 'Resultado binarizado')

%% Control de cualidad con máximos y mínimos regionales
im=imread("astablet.tif");
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')
% Extraemos maximos regionales
rmax=imregionalmax(im);
figure, ax=axes; imshow(rmax), title(ax, 'Máximos regionales')
%Suavizamos para detectar aspirinas sin entrar en los máximos pero si en
%las pastillas
ee=strel('disk',20,0);
op=imopen(im,ee);
figure, ax=axes; imshow(op), title(ax, 'Imagen después del opening')
res=imregionalmax(op);
figure, ax=axes; imshow(res), title(ax, 'Resultado')