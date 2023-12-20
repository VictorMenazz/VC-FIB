%% Cargamos imagen
im=imread('./PractFinal/Apple/54.jpg');
figure, ax=axes; imshow(im), title(ax, 'Imagen original')

g=rgb2gray(im);
figure, ax=axes; imshow(g), title(ax, 'Imagen escala de grises')

%% Sacamos el contorno
mark=zeros(size(g));
mark=uint8(mark);
mark(1,1)=g(1,1);
mark(1,end)=g(1,end);
mark(end,1)=g(end,1);
mark(end,end)=g(end,end);
mark(end,end/2)=g(end,end/2);
rec=imreconstruct(mark,g);
figure, ax=axes; imshow(rec), title(ax, 'Contornos buenos')

res=imsubtract(g,rec);
cont=edge(res,'canny');
figure, ax=axes; imshow(res), title(ax, 'Contornos de canny')
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% Cargamos red neuronal de google
net=googlenet;
im=imread("test02.jpg");
figure, ax=axes; imshow(im), title(ax, 'Imagen original')

%% Probamos de que la red neuronal reconozca la imagen que nunca ha visto
img=imresize(im,[224,224]);
[pred,scores]=classify(net,img);

%% Visualización
highscores=scores>0.02;
figure, ax=axes; bar(highscores);
cat_names=net.Layers(end).ClassNames;
xticklabels(cat_names(highscores))

%% Probamos con la red que hemos creado cambiando dos etapas
net2=trainedNetwork_1;
[pred2,scores2]=classify(net2,img);

%% Visualización
figure, ax=axes; bar(scores2);
xticklabels(net2.Layers(144,1).Classes)

%% Probamos otra imagen
net=googlenet;
im=imread("test12.jpg");
figure, ax=axes; imshow(im), title(ax, 'Imagen original')
img=imresize(im,[224,224]);

%% Probamos con la red que hemos creado cambiando dos etapas
net2=trainedNetwork_1;
[pred2,scores2]=classify(net2,img);

%% Visualización
figure, ax=axes; bar(scores2);
xticklabels(net2.Layers(144,1).Classes)

