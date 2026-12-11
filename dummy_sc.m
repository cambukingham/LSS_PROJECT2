%% ===================== PART 1 =====================
rgbImg = imread('Livingston.png');
grayImg = rgb2gray(rgbImg);
doubleImg = im2double(grayImg);

figure;
subplot(1, 2, 1); imshow(doubleImg); title('Displayed with imshow');
subplot(1, 2, 2); imagesc(doubleImg); colormap(gray); axis image;
title('Displayed with imagesc');

%% PROBLEM 1(b): ROW-WISE BLURRING
fprintf('\n===== PROBLEM 1(b): ROW BLUR =====\n');
M_values = [3, 7, 15, 31];
figure;
subplot(2,3,1); imshow(doubleImg); title('Original Image');
for i = 1:length(M_values)
    M = M_values(i);
    h = ones(1,M)/M;
    rowBlur = filter(h, 1, doubleImg, [], 2);
    subplot(2,3,i+1); imshow(rowBlur); title(['Row Blur, M = ', num2str(M)]);
end

%% PROBLEM 1(c): COLUMN-WISE BLURRING
fprintf('\n===== PROBLEM 1(c): COLUMN BLUR =====\n');
figure;
subplot(2,3,1); imshow(doubleImg); title('Original Image');
for i = 1:length(M_values)
    M = M_values(i);
    h = ones(M,1)/M;
    colBlur = filter(h, 1, doubleImg, [], 1);
    subplot(2,3,i+1); imshow(colBlur); title(['Column Blur, M = ', num2str(M)]);
end

%% PROBLEM 1(d): TWO-DIMENSIONAL BLURRING
fprintf('\n===== PROBLEM 1(d): 2-D BLUR =====\n');
M_values_2D = [7, 15];
figure;
subplot(1,3,1); imshow(doubleImg); title('Original Image');
for i = 1:length(M_values_2D)
    M = M_values_2D(i);
    Havg = ones(M,M)/(M^2);
    blurredImg = conv2(doubleImg, Havg, 'same');

    % Separability check: 2-D average = column average then row average
    ysep = conv2(conv2(doubleImg, ones(M,1)/M, 'same'), ones(1,M)/M, 'same');
    fprintf('M = %d: max |2-D conv - separable cascade| = %.2e\n', ...
        M, max(abs(blurredImg(:) - ysep(:))));

    subplot(1,3,i+1); imshow(blurredImg); title(['2D Blur, M = ', num2str(M)]);
end

%% PROBLEM 2(a): FIRST DIFFERENCES ALONG ROWS AND COLUMNS
fprintf('\n===== PROBLEM 2(a): 1-D DIFFERENCES =====\n');
d = [1 -1];
rowEdges = filter(d, 1, doubleImg, [], 2);
colEdges = filter(d, 1, doubleImg, [], 1);
figure;
subplot(1,3,1); imshow(doubleImg); title('Original Image');
subplot(1,3,2); imshow(abs(rowEdges), [0 1]); title('Row-wise Differences');
subplot(1,3,3); imshow(abs(colEdges), [0 1]); title('Column-wise Differences');

%% PROBLEM 2(b): 2-D DIFFERENCE FILTERS
fprintf('\n===== PROBLEM 2(b): 2-D DIFFERENCE KERNELS =====\n');
Dx = [0 0 0; -1 1 0; 0 0 0];
Dy = [0 -1 0; 0 1 0; 0 0 0];
Gx = conv2(doubleImg, Dx, 'same');
Gy = conv2(doubleImg, Dy, 'same');
figure;
subplot(1,3,1); imshow(doubleImg); title('Original Image');
subplot(1,3,2); imshow(abs(Gx), [0 1]); title('Dx Edge Detection');
subplot(1,3,3); imshow(abs(Gy), [0 1]); title('Dy Edge Detection');

%% PROBLEM 2(c): EDGE MAGNITUDE AND THRESHOLDING
fprintf('\n===== PROBLEM 2(c): EDGE FRACTIONS =====\n');
G = sqrt(Gx.^2 + Gy.^2);
thresholds = [0.05, 0.10, 0.20];
figure;
subplot(2,2,1); imshow(G, [0 max(G(:))]); title('Combined Edge Magnitude');
for i = 1:length(thresholds)
    tau = thresholds(i);
    E = G >= tau;
    fprintf('tau = %.2f: edge pixels = %d, fraction = %.4f (%.2f%%)\n', ...
        tau, nnz(E), mean(E(:)), 100*mean(E(:)));
    subplot(2,2,i+1); imshow(E); title(['Threshold = ', num2str(tau)]);
end

%% PROBLEM 2(d): EDGE DETECTION AFTER BLURRING
fprintf('\n===== PROBLEM 2(d): EDGE FRACTIONS AFTER BLUR =====\n');
Havg7 = ones(7,7)/49;
blurredImg = conv2(doubleImg, Havg7, 'same');
Gx_blur = conv2(blurredImg, Dx, 'same');
Gy_blur = conv2(blurredImg, Dy, 'same');
G_blur = sqrt(Gx_blur.^2 + Gy_blur.^2);
tau = 0.10;
E_orig = G >= tau;
E_blur = G_blur >= tau;
fprintf('tau = %.2f, original: edge pixels = %d, fraction = %.4f (%.2f%%)\n', ...
    tau, nnz(E_orig), mean(E_orig(:)), 100*mean(E_orig(:)));
fprintf('tau = %.2f, blurred:  edge pixels = %d, fraction = %.4f (%.2f%%)\n', ...
    tau, nnz(E_blur), mean(E_blur(:)), 100*mean(E_blur(:)));

figure;
subplot(2,3,1); imshow(doubleImg); title('Original Image');
subplot(2,3,2); imshow(G, [0 max(G(:))]); title('Original Edge Magnitude');
subplot(2,3,3); imshow(E_orig); title('Original Thresholded Edges');
subplot(2,3,4); imshow(blurredImg); title('7x7 Blurred Image');
subplot(2,3,5); imshow(G_blur, [0 max(G(:))]); title('Blurred Edge Magnitude');
subplot(2,3,6); imshow(E_blur); title('Blurred Thresholded Edges');

%% ===================== PART 2 =====================
% (Your Part 2 code, unchanged except for the header.)
% Note: this block prints the zeros for the moving-average responses.
fprintf('\n===== PART 2 (Fourier) =====\n');
rgbImg2 = imread('Livingston.png');
x2 = im2double(rgb2gray(rgbImg2));
[P,Q] = size(x2);

M_values = [3 7 15 31];
w = linspace(0,pi,1000);
figure; hold on;
for i = 1:length(M_values)
    M = M_values(i);
    H = abs(sin(M*w/2) ./ (M*sin(w/2)));
    H(1) = 1;
    plot(w,H,'LineWidth',1.5);
    r = 1:floor(M/2);
    zeroFreq = 2*pi*r/M;
    fprintf('\nZeros for M = %d:\n',M);
    disp(zeroFreq);
end
xlabel('\omega (rad/sample)'); ylabel('|H_M(e^{j\omega})|');
title('Moving Average Filter Frequency Responses');
legend('M = 3','M = 7','M = 15','M = 31'); grid on; xlim([0 pi]); hold off;

D = abs(1-exp(-1j*w));
figure; plot(w,D,'LineWidth',1.5);
xlabel('\omega (rad/sample)'); ylabel('|D(e^{j\omega})|');
title('First Difference Filter Frequency Response'); grid on; xlim([0 pi]);
fprintf('\nFirst Difference Filter:\n');
fprintf('DC gain = %.4f\n',D(1));
fprintf('Magnitude at pi = %.4f\n',D(end));

X = fft2(x2); X_centered = fftshift(X); S = log(1 + abs(X_centered));
figure;
subplot(1,2,1); imshow(x2); title('Original Grayscale Image');
subplot(1,2,2); imagesc(S); colormap gray; axis image; colorbar;
title('Log-Magnitude Spectrum');
exportgraphics(gcf,'problem4a.png','Resolution',300);

M = 15; Havg = ones(M,M)/(M^2);
x_blur = conv2(x2,Havg,'same');
X_blur = fft2(x_blur); X_blur_centered = fftshift(X_blur);
S_blur = log(1 + abs(X_blur_centered));
figure;
subplot(2,2,1); imshow(x2); title('Original Image');
subplot(2,2,2); imshow(x_blur); title('Image Blurred Using 15x15 Filter');
subplot(2,2,3); imagesc(S); axis image; clim([0 max(S(:))]); title('Original Image Spectrum');
subplot(2,2,4); imagesc(S_blur); axis image; clim([0 max(S(:))]); title('Blurred Image Spectrum');
colormap gray; colorbar;
exportgraphics(gcf,'problem4b.png','Resolution',300);

Dx4 = [0 0 0; -1 1 0; 0 0 0];
Dy4 = [0 -1 0; 0 1 0; 0 0 0];
Gx4 = conv2(x2,Dx4,'same'); Gy4 = conv2(x2,Dy4,'same');
GX = fftshift(fft2(Gx4)); GY = fftshift(fft2(Gy4));
Sx = log(1 + abs(GX)); Sy = log(1 + abs(GY));
edgeMax = 0.3; specMax = max([Sx(:); Sy(:)]);
figure;
subplot(2,2,1); imshow(abs(Gx4), [0 edgeMax]); title('Dx Filtered Image');
subplot(2,2,2); imshow(abs(Gy4), [0 edgeMax]); title('Dy Filtered Image');
subplot(2,2,3); imagesc(Sx, [0 specMax]); axis image; colorbar; title('Dx Log-Magnitude Spectrum');
subplot(2,2,4); imagesc(Sy, [0 specMax]); axis image; colorbar; title('Dy Log-Magnitude Spectrum');
colormap gray;
exportgraphics(gcf,'problem4c.png','Resolution',300);

%% ===================== PART 3 =====================
fprintf('\n===== PART 3: MOTION BLUR AND INVERSE FILTERING =====\n');

%% PROBLEM 5(a)
g0 = 8:-1:1; g = g0 / sum(g0);
n = 0:7; h0 = 0.95.^n; h = h0 / sum(h0);
disp('Normalized g[n] coefficients:'); disp(g);
disp('Normalized h[n] coefficients:'); disp(h);
fprintf('DC gain of g: %.6f\n', sum(g));
fprintf('DC gain of h: %.6f\n', sum(h));
figure;
subplot(1,2,1); stem(0:7, g, 'filled'); xlabel('n'); ylabel('Amplitude');
title('Impulse Response g[n]'); grid on;
subplot(1,2,2); stem(0:7, h, 'filled'); xlabel('n'); ylabel('Amplitude');
title('Impulse Response h[n]'); grid on;

%% PROBLEM 5(b)
fprintf('\n===== PROBLEM 5(b): FREQUENCY RESPONSES =====\n');
w = linspace(0, pi, 1000);
G_freq = freqz(g, 1, w);
H_freq = freqz(h, 1, w);
fprintf('|G(e^{j pi})| = %.4f (expected 4/36 = %.4f)\n', abs(G_freq(end)), 4/36);
fprintf('|H(e^{j pi})| = %.4f\n', abs(H_freq(end)));

S_h = sum(h0);
Hclosed = (1 - 0.95^8*exp(-1j*8*w)) ./ (S_h*(1 - 0.95*exp(-1j*w)));
fprintf('Closed-form check: max |H_freqz - H_closed| = %.2e\n', ...
    max(abs(H_freq - Hclosed)));

cG = sum(n.*g); cH = sum(n.*h);
fprintf('Centroid of g = %.3f samples, centroid of h = %.3f samples\n', cG, cH);

figure;
subplot(1,2,1); plot(w, abs(G_freq), 'LineWidth', 1.5);
xlabel('\omega (rad/sample)'); ylabel('|G(e^{j\omega})|');
title('Frequency Response of g[n]'); grid on;
subplot(1,2,2); plot(w, abs(H_freq), 'LineWidth', 1.5);
xlabel('\omega (rad/sample)'); ylabel('|H(e^{j\omega})|');
title('Frequency Response of h[n]'); grid on;

%% PROBLEM 5(c)
rgbImg3 = imread('Livingston.png');
x3 = im2double(rgb2gray(rgbImg3));
blurG = filter(g, 1, x3, [], 2);
blurH = filter(h, 1, x3, [], 2);
figure;
subplot(1,3,1); imshow(x3); title('Original Image');
subplot(1,3,2); imshow(blurG); title('Image Blurred Using g[n]');
subplot(1,3,3); imshow(blurH); title('Image Blurred Using h[n]');

%% PROBLEM 6(a)
fprintf('\n===== PROBLEM 6(a): POLES, ZEROS, STABILITY =====\n');
polesG = roots(g);
polesH = roots(h);
fprintf('Zeros of G (poles of Ginv): min |z| = %.4f, max |z| = %.4f\n', ...
    min(abs(polesG)), max(abs(polesG)));
fprintf('Zeros of H (poles of Hinv): min |z| = %.4f, max |z| = %.4f\n', ...
    min(abs(polesH)), max(abs(polesH)));
figure;
subplot(2,2,1); zplane(g, 1); title('Zeros and Poles of G(z)'); grid on;
subplot(2,2,2); zplane(1, g); title('Zeros and Poles of Ginv(z)'); grid on;
subplot(2,2,3); zplane(h, 1); title('Zeros and Poles of H(z)'); grid on;
subplot(2,2,4); zplane(1, h); title('Zeros and Poles of Hinv(z)'); grid on;
stableG = all(abs(polesG) < 1);
stableH = all(abs(polesH) < 1);
fprintf('G inverse is BIBO stable: %d\n', stableG);
fprintf('H inverse is BIBO stable: %d\n', stableH);
fprintf('Largest pole magnitude for G inverse: %.6f\n', max(abs(polesG)));
fprintf('Largest pole magnitude for H inverse: %.6f\n', max(abs(polesH)));

%% PROBLEM 6(b)
restoredG = filter(1, g, blurG, [], 2);
restoredH = filter(1, h, blurH, [], 2);
figure;
subplot(2,3,1); imshow(x3); title('Original Image');
subplot(2,3,2); imshow(blurG, []); title('Blurred Using g[n]');
subplot(2,3,3); imshow(blurH, []); title('Blurred Using h[n]');
subplot(2,3,5); imshow(restoredG, []); title('Restored Using Ginv(z)');
subplot(2,3,6); imshow(restoredH, []); title('Restored Using Hinv(z)');

%% PROBLEM 6(c)
sigma = 0.01;
rng(1);
noise = sigma * randn(size(x3));
noisyBlurG = blurG + noise;
noisyBlurH = blurH + noise;
restoredG_noisy = filter(1, g, noisyBlurG, [], 2);
restoredH_noisy = filter(1, h, noisyBlurH, [], 2);
figure;
subplot(2,3,1); imshow(x3); title('Original Image');
subplot(2,3,2); imshow(noisyBlurG, []); title('Noisy Blur Using g[n]');
subplot(2,3,3); imshow(noisyBlurH, []); title('Noisy Blur Using h[n]');
subplot(2,3,5); imshow(restoredG_noisy, []); title('Restored Noisy Image: g');
subplot(2,3,6); imshow(restoredH_noisy, []); title('Restored Noisy Image: h');

%% PROBLEM 6(d)
fprintf('\n===== PROBLEM 6(d): MEAN SQUARED ERROR =====\n');
MSE_G = mean((x3(:) - restoredG(:)).^2);
MSE_H = mean((x3(:) - restoredH(:)).^2);
MSE_G_noisy = mean((x3(:) - restoredG_noisy(:)).^2);
MSE_H_noisy = mean((x3(:) - restoredH_noisy(:)).^2);
fprintf('G inverse without noise: %.8e\n', MSE_G);
fprintf('H inverse without noise: %.8e\n', MSE_H);
fprintf('G inverse with noise:    %.8f\n', MSE_G_noisy);
fprintf('H inverse with noise:    %.8f\n', MSE_H_noisy);

% Predicted noise-only MSE: sigma^2 * (1/pi) * integral_0^pi |Hinv|^2 dw
wf = linspace(0, pi, 20001);
Ginv_f = freqz(1, g, wf);
Hinv_f = freqz(1, h, wf);
predG = sigma^2 * trapz(wf, abs(Ginv_f).^2) / pi;
predH = sigma^2 * trapz(wf, abs(Hinv_f).^2) / pi;
fprintf('Predicted noise-only MSE: G = %.8f, H = %.8f\n', predG, predH);
fprintf('Measured noise-only MSE:  G = %.8f, H = %.8f\n', ...
    MSE_G_noisy - MSE_G, MSE_H_noisy - MSE_H);
fprintf('Noise gain at w = pi: |1/G| = %.2f, |1/H| = %.2f\n', ...
    abs(Ginv_f(end)), abs(Hinv_f(end)));

Filter = {'g[n]'; 'h[n]'};
MSE_Without_Noise = [MSE_G; MSE_H];
MSE_With_Noise = [MSE_G_noisy; MSE_H_noisy];
MSE_Table = table(Filter, MSE_Without_Noise, MSE_With_Noise);
disp(MSE_Table);

figure;
bar([MSE_G MSE_G_noisy; MSE_H MSE_H_noisy]);
set(gca, 'XTickLabel', {'g[n]', 'h[n]'});
xlabel('Blur Filter'); ylabel('Mean Squared Error');
title('MSE Comparison With and Without Noise');
legend('Without Noise', 'With Noise'); grid on;

%% ===================== PART 4 (unchanged) =====================
% Your Part 4 code is left as-is below; it isn't part of Parts 1 and 3.