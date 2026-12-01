clear; close all; clc;

% Common parameters
fs = 22050;                         % sampling frequency (fs > 2 x 7902 Hz)
fC4 = 261.63;                       % middle C (Hz)
semis = [0 2 4 5 7 9 11];           % C D E F G A B (semitones above middle C)
octs = -4:4;                        % 4 octaves below to 4 octaves above (9 sinusoids)

noteDur = 0.3;                      % length of each note (s)
gapDur = 0.1;                       % silence between notes (s)
tt = 0:1/fs:noteDur-1/fs;           % time axis for one note
gap = zeros(1, round(gapDur*fs));   % silence between notes

% a) C-major scale, nine octave-spaced sinusoids per note, no weighting

scale = [];
for n = 1:length(semis)
    f0 = fC4 * 2^(semis(n)/12); % frequency of the note
    fk = f0 * 2.^octs; % nine octave-spaced frequencies
    xx = zeros(size(tt));
    for k = 1:length(fk)
        xx = xx + cos(2*pi*fk(k)*tt);
    end
    scale = [scale, xx, gap];
end


% Gaussian weighting as a function of log2(f), sigma = 2
fc = 440; % center of the Gaussian (between 260 and 500 Hz)
sigma = 2;

ff = 2.^(log2(10):1/12:log2(10000));
W = exp(-(log2(ff) - log2(fc)).^2 / (2*sigma^2));% same as gaussweight(fc, sigma, ff)



% Use the Gaussian weights for the nine sinusoids and try different sigma
for sigma = [0.5 1 2 3]
    scale = [];
    for n = 1:length(semis)
        f0 = fC4 * 2^(semis(n)/12);
        fk = f0 * 2.^octs;
        Wk = exp(-(log2(fk) - log2(fc)).^2 / (2*sigma^2));   % weights of the nine sinusoids
        xx = zeros(size(tt));
        for k = 1:length(fk)
            xx = xx + Wk(k) * cos(2*pi*fk(k)*tt);
        end
        scale = [scale, xx, gap];
    end

    xd = repmat(scale, 1, 3);
    xd = xd / max(abs(xd));
    fprintf('Playing sigma = %g\n', sigma);
    audiowrite(sprintf('shepard_d_sigma_%g.wav', sigma), xd, fs);
    try, soundsc(xd, fs); catch, system(sprintf('afplay shepard_d_sigma_%g.wav &', sigma)); end
    pause(length(xd)/fs + 1);
end

% e) Spectrogram of the scale played three times (sigma = 2)

sigma = 2;
scale = [];
for n = 1:length(semis)
    f0 = fC4 * 2^(semis(n)/12);
    fk = f0 * 2.^octs;
    Wk = exp(-(log2(fk) - log2(fc)).^2 / (2*sigma^2));
    xx = zeros(size(tt));
    for k = 1:length(fk)
        xx = xx + Wk(k) * cos(2*pi*fk(k)*tt);
    end
    scale = [scale, xx, gap];
end

xe = repmat(scale, 1, 3);
xe = xe / max(abs(xe));
audiowrite('shepard_e_sigma_2.wav', xe, fs);

% Spectrogram with a linear amplitude scale (same idea as plotspec)
[S, F, T] = spectrogram(xe, hann(1024), 768, 4096, fs);

figure;
imagesc(T, F, abs(S));
axis xy;
colormap(parula);
cb = colorbar;
cb.Label.String = 'Magnitude (linear)';
cb.FontSize = 16;
ylim([0 4000]);
set(gca, 'FontSize', 16);

ax = gca;
ax.Position(2) = ax.Position(2) + 0.06;
ax.Position(4) = ax.Position(4) - 0.06;

xlabel('Time (s)');
ylabel('Frequency (Hz)');
text(0.5, -0.17, '\bfFigure 3:\rm Spectrogram of Infinite Pitch Trick', ...
     'Units', 'normalized', 'HorizontalAlignment', 'center', 'FontSize', 18);

