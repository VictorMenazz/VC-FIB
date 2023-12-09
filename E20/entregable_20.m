%% Cargamos imagen
im=imread('rabbit.jpg');
figure, ax=axes; imshow(im), title(ax, 'Imagen Original')

%% Sacamos el contorno
cont=edge(im,'canny');
figure, ax=axes; imshow(cont), title(ax, 'Contornos de canny')

%% Sacamos todas las circunferencias que pasan por cada pixel de contorno
[files, cols]=find(cont);
[rim,cim]=size(im);
t_hough=zeros(size(im));
for i=1:size(files)
    fila=files(i);
    col=cols(i);
    r=58;
    for a=max(fila-r,1):min(fila+r,rim)
        b = round(-sqrt(r^2 - (fila-a)^2) + col); % raiz cuadrada negativa
        if (b >= 1 && b <= cim)
            t_hough(a,b) = t_hough(a,b) + 1;
        end
        b = round(sqrt(r^2 - (fila-a)^2) + col); % raiz cuadrara positiva 
        if (b >= 1 && b <= cim)
            t_hough(a,b) = t_hough(a,b) + 1;
        end
    end
end

figure, ax=axes; mesh(t_hough), title(ax, 'Transformada de Hough')
[cy,cx]=find(t_hough==max(t_hough(:)));
figure, ax=axes; imshow(im), title(ax, 'Circunferencia más repetida')
hold on
viscircles([cx,cy],58,'Edgecolor','g');
