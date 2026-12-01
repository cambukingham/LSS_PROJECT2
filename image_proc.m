
%%PART 1%%
% 1. Read the image into the workspace (usually as uint8)
rgbImg = imread('Livingston.png');

% 2. Convert from 3-channel RGB to 2D grayscale
grayImg = rgb2gray(rgbImg);

% 3. Convert integer pixel values [0, 255] to double precision [0, 1]
doubleImg = im2double(grayImg);

% 4. Display using imshow (standard) or imagesc (auto-scaled)
figure;
subplot(1, 2, 1);
imshow(doubleImg);
title('Displayed with imshow');

subplot(1, 2, 2);
imagesc(doubleImg);
colormap(gray); % Apply grayscale colormap since imagesc defaults to parula
axis image;     % Preserve aspect ratio
title('Displayed with imagesc');




M_values = [3, 7, 15, 31];


%% PROBLEM 1(d): TWO-DIMENSIONAL BLURRING

M_values_2D = [7, 15];

figure;

subplot(1,3,1);
imshow(doubleImg);
title('Original Image');

for i = 1:length(M_values_2D)

    M = M_values_2D(i);

    % Create 2D averaging kernel
    Havg = ones(M,M)/(M^2);

    % Apply 2D convolution
    blurredImg = conv2(doubleImg, Havg, 'same');

    subplot(1,3,i+1);
    imshow(blurredImg);
    title(['2D Blur, M = ', num2str(M)]);

end





%% PROBLEM 1(c): COLUMN-WISE BLURRING

figure;

subplot(2,3,1);
imshow(doubleImg);
title('Original Image');

for i = 1:length(M_values)

    M = M_values(i);

    % Create moving average filter
    h = ones(M,1)/M;

    % Apply filter to each column
    colBlur = filter(h, 1, doubleImg, [], 1);

    subplot(2,3,i+1);
    imshow(colBlur);
    title(['Column Blur, M = ', num2str(M)]);

end





%% PROBLEM 1(d): TWO-DIMENSIONAL BLURRING

M_values_2D = [7, 15];

figure;

subplot(1,3,1);
imshow(doubleImg);
title('Original Image');

for i = 1:length(M_values_2D)

    M = M_values_2D(i);

    % Create 2D averaging kernel
    Havg = ones(M,M)/(M^2);

    % Apply 2D convolution
    blurredImg = conv2(doubleImg, Havg, 'same');

    subplot(1,3,i+1);
    imshow(blurredImg);
    title(['2D Blur, M = ', num2str(M)]);

end




%% PROBLEM 2(a): ROW-WISE AND COLUMN-WISE EDGE DETECTION

% First difference filter
d = [1 -1];

% Apply difference filter along rows
rowEdges = filter(d, 1, doubleImg, [], 2);

% Apply difference filter along columns
colEdges = filter(d, 1, doubleImg, [], 1);

% Display results
figure;

subplot(1,3,1);
imshow(doubleImg);
title('Original Image');

subplot(1,3,2);
imshow(abs(rowEdges), []);
title('Row-wise Differences');

subplot(1,3,3);
imshow(abs(colEdges), []);
title('Column-wise Differences');





%% PROBLEM 2(b): 2D DIFFERENCE FILTERS

Dx = [0  0  0;
     -1  1  0;
      0  0  0];

Dy = [0 -1  0;
      0  1  0;
      0  0  0];

% Apply 2D convolution
Gx = conv2(doubleImg, Dx, 'same');
Gy = conv2(doubleImg, Dy, 'same');

% Display results
figure;

subplot(1,3,1);
imshow(doubleImg);
title('Original Image');

subplot(1,3,2);
imshow(abs(Gx), []);
title('Dx Edge Detection');

subplot(1,3,3);
imshow(abs(Gy), []);
title('Dy Edge Detection');



disp("hi");
%% PROBLEM 2(c): EDGE MAGNITUDE AND THRESHOLDING

% Calculate combined edge magnitude
G = sqrt(Gx.^2 + Gy.^2);

% Choose three threshold values
thresholds = [0.05, 0.10, 0.20];

figure;

subplot(2,2,1);
imshow(G, []);
title('Combined Edge Magnitude');

for i = 1:length(thresholds)

    tau = thresholds(i);

    % Apply threshold
    E = G >= tau;

    subplot(2,2,i+1);
    imshow(E);
    title(['Threshold = ', num2str(tau)]);

end



%% PROBLEM 2(d): EDGE DETECTION AFTER BLURRING

% Create 7x7 averaging filter
Havg7 = ones(7,7)/49;

% Blur original image
blurredImg = conv2(doubleImg, Havg7, 'same');

% Apply difference filters to blurred image
Gx_blur = conv2(blurredImg, Dx, 'same');
Gy_blur = conv2(blurredImg, Dy, 'same');

% Calculate combined edge magnitude
G_blur = sqrt(Gx_blur.^2 + Gy_blur.^2);

% Threshold blurred edge magnitude
tau = 0.10;
E_blur = G_blur >= tau;

% Display comparison
figure;

subplot(2,3,1);
imshow(doubleImg);
title('Original Image');

subplot(2,3,2);
imshow(G, []);
title('Original Edge Magnitude');

subplot(2,3,3);
imshow(G >= tau);
title('Original Thresholded Edges');

subplot(2,3,4);
imshow(blurredImg);
title('7x7 Blurred Image');

subplot(2,3,5);
imshow(G_blur, []);
title('Blurred Edge Magnitude');

subplot(2,3,6);
imshow(E_blur);
title('Blurred Thresholded Edges');



%%PART 2%%



%%PART 3%%
clear;
clc;
close all;




%%PART 4%%

%% Problem 4(a)
%%Importing the image
% Load original image
x = imread('Livingston.jpg');

% Convert to grayscale
x = rgb2gray(x);

% Convert pixel intensities to [0,1]
x = im2double(x);
% Compute 2D Fourier transform
X = fft2(x);

% Center the frequency spectrum
X_centered = fftshift(X);

% Calculate log-magnitude spectrum
S = log(1 + abs(X_centered));
figure;

subplot(1,2,1);
imshow(x);
title('Original Image');

subplot(1,2,2);
imagesc(S);
colormap gray;
axis image;
colorbar;
title('Original Frequency Spectrum');

exportgraphics(gcf, 'problem4a.png', ...
    'Resolution', 300);

%% Problem 4(b)

M = 15;

% Create 2D averaging kernel
Havg = ones(M,M)/(M^2);

% Blurs the original image
x_blur = conv2(x,Havg,'same');

X_blur = fft2(x_blur);

X_blur_centered = fftshift(X_blur);

S_blur = log(1 + abs(X_blur_centered));

figure;

subplot(2,2,1);
imshow(x);
title('Original Image');

subplot(2,2,2);
imshow(x_blur);
title('Blurred Image');

subplot(2,2,3);
imagesc(S);
axis image;
clim([0 max(S(:))]);
title('Original Spectrum');

subplot(2,2,4);
imagesc(S_blur);
axis image;
clim([0 max(S(:))]);
title('Blurred Spectrum');

colormap gray;

exportgraphics(gcf, 'problem4b.png', ...
    'Resolution', 300);
    %%PROBLEM 4(c)
    %% Problem 4(c)

Dx = [0  0  0;
     -1  1  0;
      0  0  0];

Dy = [0 -1  0;
      0  1  0;
      0  0  0];

% Apply edge detection filters
Gx = conv2(x,Dx,'same');
Gy = conv2(x,Dy,'same');

GX = fftshift(fft2(Gx));
GY = fftshift(fft2(Gy));

Sx = log(1 + abs(GX));
Sy = log(1 + abs(GY));

figure;

edgeMax = max([abs(Gx(:)); abs(Gy(:))]);
specMax = max([Sx(:); Sy(:)]);

subplot(2,2,1);
imshow(abs(Gx),[0 edgeMax]);
title('Vertical Edges (Dx)');

subplot(2,2,2);
imshow(abs(Gy),[0 edgeMax]);
title('Horizontal Edges (Dy)');

subplot(2,2,3);
imagesc(Sx);
axis image;
clim([0 specMax]);
title('Dx Frequency Spectrum');

subplot(2,2,4);
imagesc(Sy);
axis image;
clim([0 specMax]);
title('Dy Frequency Spectrum');

colormap gray;

exportgraphics(gcf, 'problem4c.png', ...
    'Resolution', 300);