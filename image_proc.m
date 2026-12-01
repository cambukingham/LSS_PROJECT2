%% ECE 345 PROJECT 2 -- PARTS 1 AND 2
% Conventions: 1D filtering uses filter() with zero initial conditions
% (causal, so output is delayed by about (M-1)/2 pixels). 2D filtering uses
% conv2(..., 'same') (centered output, zero padding at the boundaries).
% Requires the Signal Processing Toolbox (freqz) and Image Processing Toolbox.

clear; close all; clc;

%% ===================== PART 1 =====================

% Load, convert to grayscale, convert to double in [0,1]
rgbImg    = imread('Livingston.png');   % change to .jpg if that is your file
grayImg   = rgb2gray(rgbImg);
doubleImg = im2double(grayImg);

figure;
subplot(1,2,1); imshow(doubleImg); title('Displayed with imshow');
subplot(1,2,2); imagesc(doubleImg); colormap(gray); axis image;
title('Displayed with imagesc');

M_values = [3, 7, 15, 31];

%% PROBLEM 1(b): ROW-WISE BLURRING
figure;
subplot(2,3,1); imshow(doubleImg); title('Original Image');
for i = 1:length(M_values)
    M = M_values(i);
    h = ones(1,M)/M;
    rowBlur = filter(h, 1, doubleImg, [], 2);      % filter along each row
    subplot(2,3,i+1); imshow(rowBlur);
    title(['Row Blur, M = ', num2str(M)]);
end

%% PROBLEM 1(c): COLUMN-WISE BLURRING
figure;
subplot(2,3,1); imshow(doubleImg); title('Original Image');
for i = 1:length(M_values)
    M = M_values(i);
    h = ones(M,1)/M;
    colBlur = filter(h, 1, doubleImg, [], 1);      % filter along each column
    subplot(2,3,i+1); imshow(colBlur);
    title(['Column Blur, M = ', num2str(M)]);
end

%% PROBLEM 1(d): TWO-DIMENSIONAL BLURRING
M_values_2D = [7, 15];
figure;
subplot(1,3,1); imshow(doubleImg); title('Original Image');
for i = 1:length(M_values_2D)
    M = M_values_2D(i);
    Havg = ones(M,M)/(M^2);
    blurredImg2D = conv2(doubleImg, Havg, 'same');
    subplot(1,3,i+1); imshow(blurredImg2D);
    title(['2D Blur, M = ', num2str(M)]);
end

%% PROBLEM 2(a): ROW-WISE AND COLUMN-WISE DIFFERENCES
d = [1 -1];
rowEdges = filter(d, 1, doubleImg, [], 2);
colEdges = filter(d, 1, doubleImg, [], 1);

figure;
subplot(1,3,1); imshow(doubleImg);        title('Original Image');
subplot(1,3,2); imshow(abs(rowEdges), []); title('Row-wise Differences');
subplot(1,3,3); imshow(abs(colEdges), []); title('Column-wise Differences');

%% PROBLEM 2(b): 2D DIFFERENCE FILTERS
Dx = [0  0  0;
     -1  1  0;
      0  0  0];

Dy = [0 -1  0;
      0  1  0;
      0  0  0];

Gx = conv2(doubleImg, Dx, 'same');
Gy = conv2(doubleImg, Dy, 'same');

figure;
subplot(1,3,1); imshow(doubleImg);    title('Original Image');
subplot(1,3,2); imshow(abs(Gx), []);  title('Dx Edge Detection');
subplot(1,3,3); imshow(abs(Gy), []);  title('Dy Edge Detection');

%% PROBLEM 2(c): EDGE MAGNITUDE AND THRESHOLDING
G = sqrt(Gx.^2 + Gy.^2);
thresholds = [0.05, 0.10, 0.20];

figure;
subplot(2,2,1); imshow(G, []); title('Combined Edge Magnitude');
for i = 1:length(thresholds)
    tau = thresholds(i);
    E = G >= tau;
    subplot(2,2,i+1); imshow(E);
    title(['Threshold = ', num2str(tau)]);
end

%% PROBLEM 2(d): EDGE DETECTION AFTER 7x7 BLURRING
Havg7      = ones(7,7)/49;
blurredImg = conv2(doubleImg, Havg7, 'same');

Gx_blur = conv2(blurredImg, Dx, 'same');
Gy_blur = conv2(blurredImg, Dy, 'same');
G_blur  = sqrt(Gx_blur.^2 + Gy_blur.^2);

tau    = 0.10;
E_orig = G >= tau;
E_blur = G_blur >= tau;

figure;
subplot(2,3,1); imshow(doubleImg);  title('Original Image');
subplot(2,3,2); imshow(G, []);      title('Original Edge Magnitude');
subplot(2,3,3); imshow(E_orig);     title('Original Thresholded Edges');
subplot(2,3,4); imshow(blurredImg); title('7x7 Blurred Image');
subplot(2,3,5); imshow(G_blur, []); title('Blurred Edge Magnitude');
subplot(2,3,6); imshow(E_blur);     title('Blurred Thresholded Edges');

fprintf('Edge pixels at tau = %.2f: original = %d, blurred = %d\n', ...
        tau, nnz(E_orig), nnz(E_blur));

%% ===================== PART 2 =====================

w = linspace(0, pi, 2000);          % frequency grid, 0 <= w <= pi

%% PROBLEM 3(b): |H_M(e^{jw})| FOR M = 3, 7, 15, 31
figure; hold on; grid on;
for M = M_values
    h = ones(1,M)/M;
    H = freqz(h, 1, w);
    plot(w/pi, abs(H), 'LineWidth', 1.5, 'DisplayName', ['M = ', num2str(M)]);
end
xlabel('\omega / \pi'); ylabel('|H_M(e^{j\omega})|');
title('Moving-average magnitude response');
legend show;

% Check against closed form (11); start grid at eps to avoid 0/0 at w = 0
wc = linspace(eps, pi, 2000);
M = 7;
Hclosed = abs(sin(M*wc/2) ./ (M*sin(wc/2)));
Hnum    = abs(freqz(ones(1,M)/M, 1, wc));
fprintf('Max error closed form vs freqz (M=7): %.2e\n', max(abs(Hclosed - Hnum)));

% DC gain and first null
for M = M_values
    fprintf('M = %2d: DC gain = %.4f, first null at w = 2pi/%d = %.4f rad\n', ...
            M, sum(ones(1,M)/M), M, 2*pi/M);
end

%% PROBLEM 3(c): FIRST-DIFFERENCE FILTER
D = freqz([1 -1], 1, w);
figure;
plot(w/pi, abs(D), 'LineWidth', 1.5); hold on;
plot(w/pi, 2*abs(sin(w/2)), '--', 'LineWidth', 1.5);   % Eq. (12)
grid on;
xlabel('\omega / \pi'); ylabel('|D(e^{j\omega})|');
title('First-difference magnitude response');
legend('freqz', '2|sin(\omega/2)|', 'Location', 'northwest');

%% PROBLEM 3(d): CASCADE OF AVERAGING AND DIFFERENCE
figure; hold on; grid on;
for M = M_values
    hc = conv(ones(1,M)/M, [1 -1]);
    Hc = freqz(hc, 1, w);
    plot(w/pi, abs(Hc), 'LineWidth', 1.5, 'DisplayName', ['M = ', num2str(M)]);
end
plot(w/pi, abs(D), 'k--', 'LineWidth', 1.5, 'DisplayName', 'difference only');
xlabel('\omega / \pi'); ylabel('|H_M D|');
title('Averaging followed by differencing');
legend show;

%% PROBLEM 4(a): SPECTRUM OF ORIGINAL IMAGE
X  = fftshift(fft2(doubleImg));
S1 = log(1 + abs(X));
figure;
imagesc(S1); colormap(gray); axis image; colorbar;
xlabel('frequency index $\ell$ (DC at center)', 'Interpreter', 'latex');
ylabel('frequency index $k$ (DC at center)', 'Interpreter', 'latex');
title('Log-magnitude spectrum: original');

%% PROBLEM 4(b): SPECTRUM OF 15x15 BLURRED IMAGE
H15    = ones(15,15)/15^2;
blur15 = conv2(doubleImg, H15, 'same');
Xb     = fftshift(fft2(blur15));
S2     = log(1 + abs(Xb));
clims  = [0, max(S1(:))];                  % same display range for both

figure;
subplot(1,2,1); imagesc(S1, clims); colormap(gray); axis image; colorbar;
title('Original');
subplot(1,2,2); imagesc(S2, clims); colormap(gray); axis image; colorbar;
title('15x15 blurred');

figure;
subplot(1,2,1); imshow(doubleImg); title('Original image');
subplot(1,2,2); imshow(blur15);    title('15x15 blurred image');

%% PROBLEM 4(c): SPECTRA OF Dx AND Dy OUTPUTS
SGx = log(1 + abs(fftshift(fft2(Gx))));
SGy = log(1 + abs(fftshift(fft2(Gy))));
clims2 = [0, max([SGx(:); SGy(:)])];

figure;
subplot(1,3,1); imagesc(S1, clims);   colormap(gray); axis image; title('Original');
subplot(1,3,2); imagesc(SGx, clims2); colormap(gray); axis image; title('Dx output');
subplot(1,3,3); imagesc(SGy, clims2); colormap(gray); axis image; title('Dy output');

% Frequency responses of the kernels themselves (zero-padded to image size)
[P, Q] = size(doubleImg);
HDx = fftshift(fft2(Dx, P, Q));
HDy = fftshift(fft2(Dy, P, Q));
figure;
subplot(1,2,1); imagesc(abs(HDx)); colormap(gray); axis image; colorbar;
title('|H_{Dx}|: varies along \omega_2 (columns)');
subplot(1,2,2); imagesc(abs(HDy)); colormap(gray); axis image; colorbar;
title('|H_{Dy}|: varies along \omega_1 (rows)');

%% PROBLEM 4(d): CONVOLUTION THEOREM AND CIRCULAR CONVOLUTION
[Kp, Kq] = size(H15);

% (i) Multiplication WITHOUT padding = circular convolution
Ycirc = real(ifft2(fft2(doubleImg) .* fft2(H15, P, Q)));

% (ii) Multiplication WITH zero-padding = linear convolution
Pp = P + Kp - 1;  Qq = Q + Kq - 1;
Ylin_fft  = real(ifft2(fft2(doubleImg, Pp, Qq) .* fft2(H15, Pp, Qq)));
Ylin_full = conv2(doubleImg, H15, 'full');
fprintf('Padded FFT vs conv2 full, max abs error: %.2e\n', ...
        max(abs(Ylin_fft(:) - Ylin_full(:))));

% Crop the centered part to compare with the 'same' output
r0 = floor(Kp/2); c0 = floor(Kq/2);
Ylin_same = Ylin_fft(r0+1:r0+P, c0+1:c0+Q);
Ysame     = conv2(doubleImg, H15, 'same');
fprintf('Padded FFT (cropped) vs conv2 same, max abs error: %.2e\n', ...
        max(abs(Ylin_same(:) - Ysame(:))));

% Circular vs linear: align the circular result, then look at the difference
Ycirc_aligned = circshift(Ycirc, [-r0, -c0]);
err = abs(Ycirc_aligned - Ysame);
fprintf('Circular vs linear, max abs error: %.3f (mostly at borders)\n', max(err(:)));

figure;
imagesc(err); colormap(gray); axis image; colorbar;
title('|circular - linear| : wraparound at the image borders');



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