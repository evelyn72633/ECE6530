%% Shepard Scale Lab

% Pre-lab 2.2: Write a few lines of MATLAB code to make a plot of 10e .v 1/2=2.3/2 over the range 10 v 10.

v = -10:0.01:10;

% define the Gaussian function
g = 10 * exp(-((v - 1).^2) / (2 * 2.3^2));

% Plot the Gaussian
figure;
plot(v, g);
grid on;

xlabel('v');
ylabel('g(v)');
title('Gaussian Function');

% 3.1: Gaussian Weighting

% a) see function gaussweight

% b
ff=2.^(5:1/12:10); % creates frequencies spaced logarithmically

% c

% Generate frequencies from 55 Hz to 1760 Hz
ff = 2.^(log2(55):1/12:log2(1760));

% Define the Gaussian weighting
W = gaussweight(440, 1, ff);

% Plot using a logarithmic frequency axis
figure;
semilogx(ff, W);
grid on;

xlabel('Frequency (Hz)');
ylabel('Gaussian Weight');
title('Gaussian Weighting Centered at 440 Hz');

% d

% Plot using a linear frequency axis
figure;
plot(ff, W);
grid on;

xlabel('Frequency (Hz)');
ylabel('Gaussian Weight');
title('Gaussian Weighting - Linear Frequency Axis');


% Plot using a logarithmic frequency axis
figure;
semilogx(ff, W);
grid on;

xlabel('Frequency (Hz)');
ylabel('Gaussian Weight');
title('Gaussian Weighting - Logarithmic Frequency Axis');

% Why do these plots look different? And why is the linear frequency plot
% distorted?

% This is becaue the Gaussian weighting function is defined in terms of log_2(f) not f. 
% Therefore, the function is Gaussian along a logarithmic frequency axis.
% When plotted using plot in the first plot, the frequency axis is linear. 
% The octave spacing is not uniform in this representation, so the Gaussian appears distorted and asymmetric.
% 
% When plotted using semilogx, the frequency axis is logarithmic. 
% This makes octave intervals equally spaced, allowing the Gaussian to appear as a symmetric bell-shaped curve.
% The weighting function itself has not changed. Only the way the horizontal axis is displayed has changed.

% 3.2 Synthesize Octaves with Gaussian Weighting
% (a) Five octave-spaced notes, weighted by a Gaussian in log2(f)

fs = 8000;                    % Sampling frequency (Hz)
duration = 2;                 % seconds
t = 0:1/fs:duration-1/fs;     % Time vector

% Piano key numbers (middle C = key 40, A-440 = key 49):
% C2 = 16, C3 = 28, C4 = 40, C5 = 52, C6 = 64
keys = [16 28 40 52 64];

% Key number -> frequency
freqs = 440 * 2.^((keys - 49)/12);
% approx: 65.4, 130.8, 261.6, 523.3, 1046.5 Hz

% Gaussian from Section 3.1: centered at 440 Hz, one-octave width
fc = 440;
sigma = 1;
weights = gaussweight(fc, sigma, freqs);

% Build the sum of the five weighted sinusoids
x = zeros(size(t));
for k = 1:length(freqs)
    x = x + weights(k) * cos(2*pi*freqs(k)*t);
end

soundsc(x, fs);

% (b) Spectrogram with a long window (good frequency resolution)

winLen = 2048;                        % ~0.256 s window -> ~3.9 Hz resolution
nfft   = 4096;
overlap = round(0.75*winLen);

figure;
spectrogram(x, hamming(winLen), overlap, nfft, fs, 'yaxis');
ylim([0 1.5]);                        % kHz; the five components are below ~1.05 kHz
title('Spectrogram of five octave-spaced notes (Gaussian weighted)');

% Same thing on a linear amplitude scale, which makes the different
% peak heights easier to compare
figure;
[S, F, T] = spectrogram(x, hamming(winLen), overlap, nfft, fs);
imagesc(T, F, abs(S)); axis xy; colorbar;
ylim([0 1500]);
xlabel('Time (s)'); ylabel('Frequency (Hz)');
title('Spectrogram, linear amplitude');

% Check: amplitudes and frequencies of the peaks from one FFT
X = abs(fft(x, 2^16)) / (length(x)/2);
fAxis = (0:2^16-1) * fs / 2^16;
figure;
plot(fAxis, X); xlim([0 1500]); grid on;
hold on; stem(freqs, weights, 'r');
xlabel('Frequency (Hz)'); ylabel('Amplitude');
title('FFT of x (blue) vs. Gaussian weights at note frequencies (red)');
legend('|X(f)|', 'weights');
disp([keys; freqs; weights]');       % key, frequency, weight
