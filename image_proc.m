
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


%% PROBLEM 1(b): ROW-WISE BLURRING

M_values = [3, 7, 15, 31];

figure;

subplot(2,3,1);
imshow(doubleImg);
title('Original Image');

for i = 1:length(M_values)

    M = M_values(i);

    % Create moving average filter
    h = ones(1,M)/M;

    % Apply filter to each row
    rowBlur = filter(h, 1, doubleImg, [], 2);

    subplot(2,3,i+1);
    imshow(rowBlur);
    title(['Row Blur, M = ', num2str(M)]);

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




%%%-------------------------------------------------------------------------




%% PART 2: FOURIER ANALYSIS OF IMAGES

% Load and prepare the grayscale image
rgbImg2 = imread('Livingston.png');
x2 = im2double(rgb2gray(rgbImg2));

% Image dimensions
[P,Q] = size(x2);



%%% PROBLEM 3(b): PLOT MOVING AVERAGE FREQUENCY RESPONSES

M_values = [3 7 15 31];

% Frequency range from 0 to pi
w = linspace(0,pi,1000);

figure;
hold on;

for i = 1:length(M_values)

    M = M_values(i);

    % Calculate magnitude frequency response
    H = abs(sin(M*w/2) ./ (M*sin(w/2)));

    % Handle removable singularity at DC
    H(1) = 1;

    plot(w,H,'LineWidth',1.5);

    % Calculate and display nonzero frequencies where response vanishes
    r = 1:floor(M/2);
    zeroFreq = 2*pi*r/M;

    fprintf('\nZeros for M = %d:\n',M);
    disp(zeroFreq);

end

xlabel('\omega (rad/sample)');
ylabel('|H_M(e^{j\omega})|');
title('Moving Average Filter Frequency Responses');
legend('M = 3','M = 7','M = 15','M = 31');
grid on;
xlim([0 pi]);
hold off;


%%% PROBLEM 3(c): FIRST DIFFERENCE FREQUENCY RESPONSE

% First difference filter:
% d[n] = delta[n] - delta[n-1]

% Frequency response:
% D(e^(jw)) = 1 - e^(-jw)

% Magnitude response:
% |D(e^(jw))| = 2*abs(sin(w/2))

D = abs(1-exp(-1j*w));

figure;

plot(w,D,'LineWidth',1.5);

xlabel('\omega (rad/sample)');
ylabel('|D(e^{j\omega})|');
title('First Difference Filter Frequency Response');
grid on;
xlim([0 pi]);

% Display DC gain and maximum response
fprintf('\nFirst Difference Filter:\n');
fprintf('DC gain = %.4f\n',D(1));
fprintf('Magnitude at pi = %.4f\n',D(end));


%%% PROBLEM 4(a): ORIGINAL IMAGE 2D FOURIER SPECTRUM

% Compute 2D Fourier transform
X = fft2(x2);

% Center zero frequency
X_centered = fftshift(X);

% Calculate log magnitude spectrum
S = log(1 + abs(X_centered));

% Display original image and spectrum
figure;

subplot(1,2,1);
imshow(x2);
title('Original Grayscale Image');

subplot(1,2,2);
imagesc(S);
colormap gray;
axis image;
colorbar;
title('Log-Magnitude Spectrum');

exportgraphics(gcf,'problem4a.png','Resolution',300);



%%% PROBLEM 4(b): FOURIER SPECTRUM OF BLURRED IMAGE

% Create 15x15 averaging kernel
M = 15;
Havg = ones(M,M)/(M^2);

% Blur original image
x_blur = conv2(x2,Havg,'same');

% Compute Fourier transform of blurred image
X_blur = fft2(x_blur);

% Center frequency spectrum
X_blur_centered = fftshift(X_blur);

% Calculate log magnitude
S_blur = log(1 + abs(X_blur_centered));

% Display original and blurred images and spectra
figure;

subplot(2,2,1);
imshow(x2);
title('Original Image');

subplot(2,2,2);
imshow(x_blur);
title('Image Blurred Using 15x15 Filter');

subplot(2,2,3);
imagesc(S);
axis image;
clim([0 max(S(:))]);
title('Original Image Spectrum');

subplot(2,2,4);
imagesc(S_blur);
axis image;
clim([0 max(S(:))]);
title('Blurred Image Spectrum');

colormap gray;
colorbar;

exportgraphics(gcf,'problem4b.png','Resolution',300);



%%% PROBLEM 4(c): FOURIER SPECTRA OF EDGE FILTERED IMAGES
% Define the two-dimensional difference filters
Dx = [0  0  0;
     -1  1  0;
      0  0  0];
Dy = [0 -1  0;
      0  1  0;
      0  0  0];

% Apply filters using 2D convolution
Gx = conv2(x2,Dx,'same');
Gy = conv2(x2,Dy,'same');

% Compute centered Fourier transforms
GX = fftshift(fft2(Gx));
GY = fftshift(fft2(Gy));

% Calculate log magnitude spectra
Sx = log(1 + abs(GX));
Sy = log(1 + abs(GY));

% Shared display ranges so Dx and Dy can be compared directly
edgeMax = 0.3;                        % display clip for edge images (try 0.2 to 0.5)
specMax = max([Sx(:); Sy(:)]);        % common scale for both spectra

% Display filtered images and frequency spectra
figure;

subplot(2,2,1);
imshow(abs(Gx), [0 edgeMax]);
title('Dx Filtered Image');

subplot(2,2,2);
imshow(abs(Gy), [0 edgeMax]);
title('Dy Filtered Image');

subplot(2,2,3);
imagesc(Sx, [0 specMax]);
axis image;
colorbar;
title('Dx Log-Magnitude Spectrum');

subplot(2,2,4);
imagesc(Sy, [0 specMax]);
axis image;
colorbar;
title('Dy Log-Magnitude Spectrum');

colormap gray;

exportgraphics(gcf,'problem4c.png','Resolution',300);



%%%-------------------------------------------------------------------------


%% PART 3: MOTION BLUR AND INVERSE FILTERING


%%% PROBLEM 5(a): NORMALIZED IMPULSE RESPONSES

% First impulse response: g0[n] = 8-n, for n = 0,...,7
g0 = 8:-1:1;

% Normalize so that the sum of coefficients equals 1
g = g0 / sum(g0);

% Second impulse response: h0[n] = (0.95)^n
n = 0:7;
h0 = 0.95.^n;

% Normalize so that the sum of coefficients equals 1
h = h0 / sum(h0);

% Display coefficients
disp('Normalized g[n] coefficients:');
disp(g);

disp('Normalized h[n] coefficients:');
disp(h);

% Verify unit DC gain
fprintf('DC gain of g: %.6f\n', sum(g));
fprintf('DC gain of h: %.6f\n', sum(h));

% Plot both impulse responses
figure;

subplot(1,2,1);
stem(0:7, g, 'filled');
xlabel('n');
ylabel('Amplitude');
title('Impulse Response g[n]');
grid on;

subplot(1,2,2);
stem(0:7, h, 'filled');
xlabel('n');
ylabel('Amplitude');
title('Impulse Response h[n]');
grid on;


%%% PROBLEM 5(b): Z-TRANSFORMS AND FREQUENCY RESPONSES

% The Z-transforms are:
%
% G(z) = g(0) + g(1)z^(-1) + ... + g(7)z^(-7)
%
% H(z) = h(0) + h(1)z^(-1) + ... + h(7)z^(-7)

% Calculate frequency responses from 0 to pi
w = linspace(0, pi, 1000);

G_freq = freqz(g, 1, w);
H_freq = freqz(h, 1, w);

% Plot magnitude responses
figure;

subplot(1,2,1);
plot(w, abs(G_freq), 'LineWidth', 1.5);
xlabel('\omega (rad/sample)');
ylabel('|G(e^{j\omega})|');
title('Frequency Response of g[n]');
grid on;

subplot(1,2,2);
plot(w, abs(H_freq), 'LineWidth', 1.5);
xlabel('\omega (rad/sample)');
ylabel('|H(e^{j\omega})|');
title('Frequency Response of h[n]');
grid on;


%%% PROBLEM 5(c): APPLY HORIZONTAL MOTION BLUR

% Load the Livingston image
rgbImg3 = imread('Livingston.png');

% Convert image to grayscale and double precision
x3 = im2double(rgb2gray(rgbImg3));

% Apply g[n] along each row
% Dimension 2 means horizontal filtering
blurG = filter(g, 1, x3, [], 2);

% Apply h[n] along each row
blurH = filter(h, 1, x3, [], 2);

% Display original and blurred images
figure;

subplot(1,3,1);
imshow(x3);
title('Original Image');

subplot(1,3,2);
imshow(blurG);
title('Image Blurred Using g[n]');

subplot(1,3,3);
imshow(blurH);
title('Image Blurred Using h[n]');


%%% PROBLEM 6(a): INVERSE FILTERS, POLES AND ZEROS

% The inverse transfer functions are:
%
% Ginv(z) = 1/G(z)
% Hinv(z) = 1/H(z)
%
% In MATLAB, the inverse filters have numerator 1
% and denominators g and h, respectively.

% Find poles of the inverse filters
polesG = roots(g);
polesH = roots(h);

% Plot original filters and inverse filters
figure;

subplot(2,2,1);
zplane(g, 1);
title('Zeros and Poles of G(z)');
grid on;

subplot(2,2,2);
zplane(1, g);
title('Zeros and Poles of Ginv(z)');
grid on;

subplot(2,2,3);
zplane(h, 1);
title('Zeros and Poles of H(z)');
grid on;

subplot(2,2,4);
zplane(1, h);
title('Zeros and Poles of Hinv(z)');
grid on;

% Determine causal inverse-filter stability
stableG = all(abs(polesG) < 1);
stableH = all(abs(polesH) < 1);

fprintf('\nINVERSE FILTER STABILITY\n');

fprintf('G inverse is BIBO stable: %d\n', stableG);
fprintf('H inverse is BIBO stable: %d\n', stableH);

fprintf('Largest pole magnitude for G inverse: %.6f\n', ...
    max(abs(polesG)));

fprintf('Largest pole magnitude for H inverse: %.6f\n', ...
    max(abs(polesH)));


%%% PROBLEM 6(b): RESTORE BLURRED IMAGES

% Apply inverse of g[n] to the image blurred with g[n]
% Apply inverse of h[n] to the image blurred with h[n]
%
% filter() uses zero initial conditions.

restoredG = filter(1, g, blurG, [], 2);
restoredH = filter(1, h, blurH, [], 2);

% Display original, blurred, and restored images
figure;

subplot(2,3,1);
imshow(x3);
title('Original Image');

subplot(2,3,2);
imshow(blurG, []);
title('Blurred Using g[n]');

subplot(2,3,3);
imshow(blurH, []);
title('Blurred Using h[n]');

subplot(2,3,5);
imshow(restoredG, []);
title('Restored Using Ginv(z)');

subplot(2,3,6);
imshow(restoredH, []);
title('Restored Using Hinv(z)');


%%% PROBLEM 6(c): ADD GAUSSIAN NOISE AND RESTORE

% Standard deviation of Gaussian noise
sigma = 0.01;

% Set random seed so results can be reproduced
rng(1);

% Generate independent Gaussian noise samples
noise = sigma * randn(size(x3));

% Add noise to both blurred images
noisyBlurG = blurG + noise;
noisyBlurH = blurH + noise;

% Apply inverse filters to noisy blurred images
restoredG_noisy = filter(1, g, noisyBlurG, [], 2);
restoredH_noisy = filter(1, h, noisyBlurH, [], 2);

% Display results
figure;

subplot(2,3,1);
imshow(x3);
title('Original Image');

subplot(2,3,2);
imshow(noisyBlurG, []);
title('Noisy Blur Using g[n]');

subplot(2,3,3);
imshow(noisyBlurH, []);
title('Noisy Blur Using h[n]');

subplot(2,3,5);
imshow(restoredG_noisy, []);
title('Restored Noisy Image: g');

subplot(2,3,6);
imshow(restoredH_noisy, []);
title('Restored Noisy Image: h');


%%% PROBLEM 6(d): CALCULATE MEAN SQUARED ERROR

% MSE without noise
MSE_G = mean((x3(:) - restoredG(:)).^2);
MSE_H = mean((x3(:) - restoredH(:)).^2);

% MSE with noise
MSE_G_noisy = mean((x3(:) - restoredG_noisy(:)).^2);
MSE_H_noisy = mean((x3(:) - restoredH_noisy(:)).^2);

% Display numerical results
fprintf('\nMEAN SQUARED ERROR RESULTS\n');

fprintf('G inverse without noise: %.8f\n', MSE_G);
fprintf('H inverse without noise: %.8f\n', MSE_H);

fprintf('G inverse with noise: %.8f\n', MSE_G_noisy);
fprintf('H inverse with noise: %.8f\n', MSE_H_noisy);

% Create comparison table
Filter = {'g[n]'; 'h[n]'};

MSE_Without_Noise = [MSE_G; MSE_H];
MSE_With_Noise = [MSE_G_noisy; MSE_H_noisy];

MSE_Table = table(Filter, MSE_Without_Noise, ...
    MSE_With_Noise);

disp(MSE_Table);

% Plot MSE comparison
figure;

bar([MSE_G MSE_G_noisy;
     MSE_H MSE_H_noisy]);

set(gca, 'XTickLabel', {'g[n]', 'h[n]'});
xlabel('Blur Filter');
ylabel('Mean Squared Error');
title('MSE Comparison With and Without Noise');
legend('Without Noise', 'With Noise');
grid on;


%%% PROBLEM 6(e): CAUSES OF MOTION BLUR AND ESTIMATION

% Conceptual question - no MATLAB implementation required.
%
% Two possible causes of motion blur in a camera mounted
% on a moving robot are:
%
% 1. Translation:
% The robot moves forward or sideways while the camera is
% collecting light, causing objects to shift across the image.
%
% 2. Rotation:
% The robot rotates while the camera is collecting light,
% causing the camera's viewing direction to change.
%
% Measurements that could help estimate the blur include:
% - Robot linear velocity.
% - Robot angular velocity.
% - Camera exposure time.
% - Camera orientation and calibration.
% - Motion measurements from wheel encoders or an IMU.
%
% These measurements can help estimate the direction and
% extent of image motion before attempting restoration.





%%%-------------------------------------------------------------------------




%%PART 4%%
%% Problem 4(a)
%%Importing the image
% Load original image
x = imread('Livingston.png');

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
%% PART 4: CONNECTION TO CONVOLUTIONAL NEURAL NETWORKS

%% PROBLEM 7(a): CONVOLUTIONAL KERNELS AND FEATURE MAPS

% A convolutional kernel is a small matrix of weights that slides
% across an image and calculates a weighted sum of nearby pixels.
% The resulting output is called a feature map, which highlights
% features such as edges and patterns.
%
% This is similar to the filtering in Part 1, except CNNs use
% cross-correlation, where the kernel is not flipped.
% The given kernel detects horizontal changes in pixel intensity,
% highlighting vertical edges.


%% PROBLEM 7(b): TRADITIONAL FILTERS VS. CNN FILTERS

% Traditional filters use coefficients that are manually selected
% for a specific purpose, such as blurring or edge detection.
%
% CNN filters learn their coefficients during training by adjusting
% them to reduce prediction errors and identify useful image features.


%% PROBLEM 7(c): LINEARITY, BIAS, AND RELU

% With fixed coefficients and zero bias, Equation 22 is linear
% because it satisfies superposition.
%
% A nonzero bias makes the operation affine rather than linear.
% ReLU replaces negative values with zero and leaves positive
% values unchanged.
%
% Since ReLU is nonlinear, a CNN containing ReLU is generally
% not an LTI system.


%% PROBLEM 7(d): FOURIER ANALYSIS OF CNN FILTERS

% Fourier analysis helps determine spatial frequencies for
% a fixed linear CNN filter emphasizes or suppresses.
%
% Averaging filters limits high frequencies, while edge
% detection filters emphasize rapid changes in pixel intensity.
%
% An entire CNN cannot be represented by a single frequency
% response because it contains nonlinear operations such as ReLU.


%% PROBLEM 7(e): CONNECTION TO LINEAR SYSTEMS AND SIGNALS

% Impulse response, convolution, and frequency response help
% explain how CNNs process images.
%
% The impulse response describes a linear filter, convolution
% applies the filter to extract features, and frequency response
% explains which spatial frequencies are emphasized or suppressed.
%
% CNNs build on these concepts by learning their own filter
% coefficients and combining them to recognize more complex
% image patterns.