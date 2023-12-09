%% Cargamos datos
load df_fulles.mat
load('df_fulles.mat', 'df_norm')
tmp=df_norm(1,:);

%% Rescatar contorno
figure, ax=axes; plot(log(abs(tmp))), title(ax, 'Descriptores escogidos')

ss2=ifft(tmp);
rows=round(real(ss2)+300);
cols=round(imag(ss2)+300);
aux2=zeros(600);
aux2(sub2ind(size(aux2),rows,cols))=1;
figure, ax=axes; imshow(aux2), title(ax, 'Imagen con todos los desccriptores')

%% Con 20 descriptores
N=20;
tmp2=df_norm(1,:);
tmp2(N+1:end-N)=0;
figure, ax=axes; plot(log(abs(tmp2))), title(ax, 'Descriptores escogidos')

ss=ifft(tmp2);

r = round(max(real(ss)) - min(real(ss))+1);
c = round(max(imag(ss)) - min(imag(ss))+1);

rows=round(real(ss) - min(real(ss)) +1);
cols=round(imag(ss) - min(imag(ss)) +1);
aux=zeros(r,c);
aux(sub2ind(size(aux),rows,cols))=1;
figure, ax=axes; imshow(aux), title(ax, 'Imagen con 20 desccriptores')

%% How features work (Classification)
tmp=df_norm(1,:);
%1000 descriptores de furier por cada hoja
%48 vectores de características de 1000 variables y una sola
%columna de etiqueta
feats=zeros(48,1001); 

feats(:,1:1000)=abs(df_norm(:,1:1000));
feats(:,end)=label_tree(:);

%% With 20
feats20=zeros(48,21);
feats20(:,1:20)=abs(df_norm(:,1:20));
feats20(:,end)=label_tree(:);