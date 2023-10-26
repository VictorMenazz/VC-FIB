%% Cargamos imagenes
im=imread("blob3.tif");
figure, ax=axes; imshow(im), title(ax, 'Imagen Condición')
mark=im;
mark(2:end-1,2:end-1)=0;
figure, ax=axes; imshow(mark), title(ax, 'Imagen de marcas')

%% Aplicamos dilatación condicional
ee=strel('disk',1);
dilc=imdilate(mark,ee)&im;
figure, ax=axes; imshow(dilc), title(ax, 'Dilatación condicional')

for i = 1:30
    dilc=imdilate(dilc,ee)&im;
end
figure, ax=axes; imshow(dilc), title(ax, 'Dilatación condicional x30')

%% Reconstrucción
rec=imreconstruct(mark,im);
figure, ax=axes; imshow(rec), title(ax, 'Reconstrucción')

%% Imagen sin objetos en los bordes
res=imsubtract(im,rec);
figure, ax=axes; imshow(res), title(ax, 'Resultado sin objetos en bordes')

%% Cerrar agujeros de una imagen
% No se usa erusión condicional sino que se invierte la imagen
im=imread('pcbholes.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen original')
neg=~im;
figure, ax=axes; imshow(neg), title(ax, 'Imagen invertida')

mark=neg;
mark(2:end-1,2:end-1)=0;
figure, ax=axes; imshow(mark), title(ax, 'Markers')

% Reconstruimos
rec=imreconstruct(mark,neg);
figure, ax=axes; imshow(rec), title(ax, 'Reconstrucción')

% Encontramos los agujeros
agujeros=imsubtract(neg,rec);
figure, ax=axes; imshow(agujeros), title(ax, 'Agujeros')

%% Escoger objeto de una imagen
im=imread('tools.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen original')

% Sacamos una imagen de marcas que nos permita eliminar los objetos que no
% queremos
ee=strel('disk',8);
mark=imerode(im,ee);
figure, ax=axes; imshow(mark), title(ax, 'Markers')

% Ya podemos seleccionar los dos objetos "más anchos"
rec=imreconstruct(mark,im);
figure, ax=axes; imshow(rec), title(ax, 'Recontrucción')

%% Escoger las letras PSI
im=imread('letters.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen original')

% Sacamos marcas
ee=strel('rectangle',[10,2]);
mark=imerode(im,ee);
figure, ax=axes; imshow(mark), title(ax, 'Markers')

% Ya podemos seleccionar las PSI's
rec=imreconstruct(mark,im);
figure, ax=axes; imshow(rec), title(ax, 'Recontrucción')

%% Opening y Closing 
im=imread('blob.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen original')

ee=strel('disk',5);
op=imopen(im,ee);
figure, ax=axes; imshow(op), title(ax, 'Open')

cl=imclose(im,ee);
figure, ax=axes; imshow(cl), title(ax, 'Close')

%% Aplicar conceptos para hacer control de cualidad
% Queremos ver si los dientes tienen las medidas correctas o se han
% desgastado
im=imread('gear.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen original')

% El cero del strel muestra el circulo perfecto, antes no lo hacía por
% eficienca computacional
ee=strel('disk',15,0);
op=imopen(im,ee);
figure, ax=axes; imshow(op), title(ax, 'Open')

% Obtenemos solo los dientes porque borramos el interior
dientes=imsubtract(im,op);
figure, ax=axes; imshow(dientes), title(ax, 'Dientes')

% Ponemos nombre a cada objeto por separado
lab=bwlabel(dientes);
figure, ax=axes; imshow(lab,[]), title(ax, 'Dientes etiquetados')
%impixelinfo
colormap colorcube


%% Búsqueda de SKIZ
%Puntos que equidistan de blobs (objetos de blanco a negro)
im=imread('blob3.tif');
figure, ax=axes; imshow(im), title(ax, 'Imagen original')

skiz=bwskel(~im);
figure, ax=axes; imshow(skiz), title(ax, 'SKIZ')
figure, ax=axes; imshow(imfuse(im,skiz)), title(ax, 'Imagen Original + SKIZ')

dist=bwdist(im);
figure, ax=axes; mesh(dist), title(ax, 'Transformada de distancia')