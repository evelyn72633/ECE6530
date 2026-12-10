
clear;
close all;
clc;

%% 4(a)
fs = 22050;
duration = 0.30;
gap_duration = 0.04;

note_length = round(duration*fs);
gap_length = round(gap_duration*fs);
samples_per_note = note_length + gap_length;

n = 0:note_length-1;
t = n/fs;

keys = [40 42 44 45 47 49 51];
note_names = {'C4', 'D4', 'E4', 'F4', 'G4', 'A4', 'B4'};

octaves = -4:4;
num_notes = length(keys);
num_repeats = 5;

fade_length = round(0.01*fs);
fade = 0.5 - 0.5*cos(pi*(0:fade_length-1)/(fade_length-1));

envelope = ones(1, note_length);
envelope(1:fade_length) = fade;
envelope(end-fade_length+1:end) = fliplr(fade);

x_unweighted = zeros(1, num_notes*num_repeats*samples_per_note);

fprintf('\n4(a): C-Major Scale Synthesis\n');

for ii = 1:num_notes
    f0 = 440*2^((keys(ii)-49)/12);
    
    fprintf('%s: fundamental frequency = %.3f Hz\n', ...
        note_names{ii}, f0);
end

for ii = 1:num_repeats
    for jj = 1:num_notes
        f0 = 440*2^((keys(jj)-49)/12);
        note = zeros(1, note_length);

        for kk = 1:length(octaves)
            f = f0*2^octaves(kk);
            note = note + cos(2*pi*f*t);
        end

        note = note .* envelope;

        idx_start = ((ii-1)*num_notes + jj-1)*samples_per_note + 1;
        idx_end = idx_start + note_length-1;

        x_unweighted(idx_start:idx_end) = note;
    end
end

x_unweighted = x_unweighted/max(abs(x_unweighted));

figure;
t_unweighted = (0:length(x_unweighted)-1)/fs;
plot(t_unweighted, x_unweighted);
grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('4(a)');


%% 4(b)
fprintf('\n4(b): C-Major Scale Played 5 Times\n');
fprintf('Number of notes = %d\n', num_notes*num_repeats);
fprintf('Sampling frequency = %d Hz\n', fs);
fprintf('Total duration = %.3f seconds\n', length(x_unweighted)/fs);

figure;
plot(t_unweighted, x_unweighted);
grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('4(b)');


%% 4(c)
fc = 440;
sigma = 2;

ff = 2.^(3:0.01:14);
W = zeros(size(ff));

for ii = 1:length(ff)
    W(ii) = exp(-((log2(ff(ii))-log2(fc))^2)/(2*sigma^2));
end

fprintf('\n4(c): Gaussian Weighting\n');
fprintf('Center frequency = %.1f Hz\n', fc);
fprintf('Sigma = %.1f\n', sigma);

figure;
plot(log2(ff), W, 'LineWidth', 1.5);
grid on;

xlabel('log_2(f)');
ylabel('W(f)');
title('4(c)');

figure;
semilogx(ff, W, 'LineWidth', 1.5);
grid on;

xlabel('Frequency (Hz)');
ylabel('W(f)');
title('4(c): Gaussian Weighting vs. Frequency');


%% 4(d)
x_weighted = zeros(1, num_notes*num_repeats*samples_per_note);

fprintf('\n4(d): Shepard Scale With Gaussian Weighting\n');

for ii = 1:num_repeats
    for jj = 1:num_notes
        f0 = 440*2^((keys(jj)-49)/12);
        note = zeros(1, note_length);

        for kk = 1:length(octaves)
            f = f0*2^octaves(kk);

            A = exp(-((log2(f)-log2(fc))^2)/(2*sigma^2));

            note = note + A*cos(2*pi*f*t);
        end

        note = note .* envelope;

        idx_start = ((ii-1)*num_notes + jj-1)*samples_per_note + 1;
        idx_end = idx_start + note_length-1;

        x_weighted(idx_start:idx_end) = note;
    end
end

x_weighted = x_weighted/max(abs(x_weighted));

t_weighted = (0:length(x_weighted)-1)/fs;

figure;
plot(t_weighted, x_weighted);
grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('4(d): Played Five Times With Gaussian Weighting');

f0 = 440;
freq_A4 = zeros(1, length(octaves));
A_A4 = zeros(1, length(octaves));

for ii = 1:length(octaves)
    freq_A4(ii) = f0*2^octaves(ii);
    A_A4(ii) = exp(-((log2(freq_A4(ii))-log2(fc))^2)/(2*sigma^2));
end

fprintf('\n4(d): Frequency Components of A4\n');

for ii = 1:length(octaves)
    fprintf('Frequency = %.3f Hz, Amplitude = %.6f\n', ...
        freq_A4(ii), A_A4(ii));
end

figure;
stem(log2(freq_A4), A_A4, 'filled');
grid on;

xlabel('log_2(f)');
ylabel('Amplitude');
title('4(d): Gaussian Weights for the A4 Octave Components');


%% 4(e)
num_spectrogram_repeats = 3;

total_samples = num_spectrogram_repeats*num_notes*samples_per_note;
x_three = x_weighted(1:total_samples);

window_length = 4096;
overlap = 3072;
nfft = 8192;

window = 0.54 - 0.46*cos(2*pi*(0:window_length-1)'/(window_length-1));

hop = window_length-overlap;
num_frames = floor((length(x_three)-window_length)/hop)+1;

S = zeros(nfft/2+1, num_frames);

for ii = 1:num_frames
    idx = (ii-1)*hop + (1:window_length);

    frame = x_three(idx).' .* window;
    X_frame = fft(frame, nfft);

    S(:,ii) = 2*abs(X_frame(1:nfft/2+1))/sum(window);
end

F = (0:nfft/2)*fs/nfft;
T = ((0:num_frames-1)*hop + (window_length-1)/2)/fs;

figure;
imagesc(T, F, S);
axis xy;
colorbar;
grid on;
ylim([0 8500]);

xlabel('Time (s)');
ylabel('Frequency (Hz)');
title('4(e): Shepard Scale Spectrogram');

figure;
imagesc(T, F, S);
axis xy;
colorbar;
grid on;
ylim([0 1500]);

xlabel('Time (s)');
ylabel('Frequency (Hz)');
title('4(e): Shepard Scale Spectrogram (0-1500 Hz)');

S_dB = 20*log10(S + 1e-12);

figure;
imagesc(T, F, S_dB);
axis xy;
colorbar;
grid on;
ylim([0 8500]);
caxis([max(S_dB(:))-60 max(S_dB(:))]);

xlabel('Time (s)');
ylabel('Frequency (Hz)');
title('4(e): Shepard Scale Spectrogram (dB)');

fprintf('\n4(e): Spectrogram Verification\n');
fprintf('Number of repetitions = %d\n', num_spectrogram_repeats);
fprintf('Number of notes = %d\n', num_spectrogram_repeats*num_notes);
fprintf('Window length = %d samples\n', window_length);
fprintf('FFT length = %d\n', nfft);
fprintf('Frequency bin spacing = %.3f Hz\n', fs/nfft);

fprintf('\nThe spectral components rise in frequency and\n');
fprintf('their amplitudes follow a fixed Gaussian envelope.\n');
fprintf('Higher components will fade while lower components appear,\n');
fprintf('creating the illusion of a continuously rising pitch.\n');


%% 4(f)
keys_12 = 40:51;
num_notes_12 = length(keys_12);
num_repeats_12 = 5;

x_12 = zeros(1, num_notes_12*num_repeats_12*samples_per_note);

fprintf('\n4(f): Twelve Note Shepard Scale\n');

for ii = 1:num_repeats_12
    for jj = 1:num_notes_12
        f0 = 440*2^((keys_12(jj)-49)/12);
        note = zeros(1, note_length);

        for kk = 1:length(octaves)
            f = f0*2^octaves(kk);

            A = exp(-((log2(f)-log2(fc))^2)/(2*sigma^2));

            note = note + A*cos(2*pi*f*t);
        end

        note = note .* envelope;

        idx_start = ((ii-1)*num_notes_12 + jj-1)*samples_per_note + 1;
        idx_end = idx_start + note_length-1;

        x_12(idx_start:idx_end) = note;
    end
end

x_12 = x_12/max(abs(x_12));

t_12 = (0:length(x_12)-1)/fs;

figure;
plot(t_12, x_12);
grid on;

xlabel('Time (s)');
ylabel('Amplitude');
title('4(f): Twelve Note Shepard Scale');

fprintf('Number of notes per repetition = %d\n', num_notes_12);
fprintf('Number of repetitions = %d\n', num_repeats_12);
fprintf('Total number of notes = %d\n', num_notes_12*num_repeats_12);


%% 4(g): Scale Audio
% For variable play_mode:
% 1 = C Major scale without Gaussian weighting
% 2 = C Major Shepard scale with Gaussian weighting
% 3 = Twelve note chromatic Shepard scale
% 4 = Three repetitions of the weighted C Major scale

play_mode = 2;

if play_mode == 1
    fprintf('Playing C-Major scale without Gaussian weighting.\n');
    soundsc(x_unweighted, fs);

elseif play_mode == 2
    fprintf('Playing Gaussian-weighted C-Major Shepard scale.\n');
    soundsc(x_weighted, fs);

elseif play_mode == 3
    fprintf('Playing twelve-note chromatic Shepard scale.\n');
    soundsc(x_12, fs);

elseif play_mode == 4
    fprintf('Playing three repetitions of the weighted scale.\n');
    soundsc(x_three, fs);

end

audiowrite('Shepard_Scale_CMajor.wav', x_weighted, fs);
audiowrite('Shepard_Scale_Chromatic.wav', x_12, fs);
audiowrite('CMajor_Unweighted.wav', x_unweighted, fs);

fprintf('\n4(h): Audio Files Saved Successfully\n');
fprintf('Shepard_Scale_CMajor.wav\n');
fprintf('Shepard_Scale_Chromatic.wav\n');
fprintf('CMajor_Unweighted.wav\n');