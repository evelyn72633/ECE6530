%% Lab P-11: Frequency Response -- Hearing Test
% ECE 5530 Digital Signal Processing | Project 5 (Group #5)
% Name: Yewon Kim      Group members: Edward, Rachel, Sydney
% Date: 12.10.2026
%
% Task: test my hearing and present the result as threshold vs log(f).
% Files: hear_sinus.m (plays a tone, asks "heard it?"), run_hearing_test.m
% (the test), virtual_listener.m + make_sample_data.m (simulated data only).
%
% How to use: run  res = run_hearing_test('real');  (saves hearing_results.mat),
% then Publish this file. Without hearing_results.mat the report uses
% SIMULATED sample data and labels the plots as such.

clear; clc; close all;

%% 1. Equipment and conditions
headphones  = 'Sony WH-1000XM4, wired (3.5 mm)';
hp_response = 'Rated 4 Hz - 40 kHz wired (sony.com spec); measured curve has extra bass and a 5-6 kHz peak (soundguys.com)';
room        = 'Quiet bedroom, ~35 dBA (not measured)';
volume_note = 'Laptop volume fixed at about 25 %';
fprintf('Headphones : %s\nResponse   : %s\nRoom       : %s\nVolume     : %s\n', ...
        headphones, hp_response, room, volume_note);

%% 2. Method
% Pure tones (1 s, random phase, 10 ms ramps). Bekesy tracking: heard -> next
% tone 5 dB quieter, not heard -> 5 dB louder; threshold = mean of the last 4
% of 6 reversals. 7 frequencies (250 Hz - 12 kHz), measured once because of
% time limits, random order, 10 % silent catch trials. Level in dB re full
% scale (relative, not SPL).

%% 3. Load the data
here = fileparts(mfilename('fullpath'));
dataFile = fullfile(here, 'hearing_results.mat');
tag = '';
if ~exist(dataFile, 'file')
    dataFile = fullfile(here, 'sample_results_simulated.mat');
    if ~exist(dataFile, 'file'), make_sample_data; end
    tag = ' (SIMULATED)';
end
S = load(dataFile);  res = S.res;

f    = res.freqs;                % Hz
thr  = res.thr;                  % threshold of each run (dBFS)
mthr = res.meanThr;              % mean over runs
nRun = size(thr, 2);

fprintf('\n  Freq(Hz)  ');  fprintf('run%d  ', 1:nRun);  fprintf('mean (dBFS)\n');
for i = 1:numel(f)
    fprintf('  %7d  ', f(i));  fprintf('%6.1f', thr(i,:));  fprintf('  %6.1f\n', mthr(i));
end

%% 4. Threshold of hearing vs frequency
% y axis reversed like an audiogram: higher on the plot = more sensitive.
figure('Position', [100 100 720 450]);
semilogx(f, thr, '.', 'MarkerSize', 14); hold on
semilogx(f, mthr, 'k-o', 'LineWidth', 2, 'MarkerFaceColor', 'k');
set(gca, 'YDir', 'reverse', 'XTick', [125 250 500 1000 2000 4000 8000 16000], ...
    'XTickLabel', {'125','250','500','1k','2k','4k','8k','16k'});
grid on; xlim([100 20000]);
xlabel('Frequency (Hz, log scale)'); ylabel('Threshold (dB re full scale)');
title(['Hearing threshold vs frequency' tag]);
legend([compose('run %d', 1:nRun), {'mean'}], 'Location', 'south');

%% 5. Where does sensitivity drop significantly?
% "Significant" = threshold 10 dB above the best (lowest) one. The crossing
% is found with find() and interpolated on the log-frequency axis.
[best, kb] = min(mthr);
lim = best + 10;
lf  = log10(f);

i = find(mthr(1:kb) > lim, 1, 'last');            % low side of the peak
if isempty(i), fLow = NaN;
else, fLow = 10^interp1(mthr([i i+1]), lf([i i+1]), lim); end

j = kb - 1 + find(mthr(kb:end) > lim, 1, 'first'); % high side of the peak
if isempty(j) || j <= kb, fHigh = NaN;
else, fHigh = 10^interp1(mthr([j-1 j]), lf([j-1 j]), lim); end

fprintf('\nBest frequency: %g Hz (%.1f dBFS)\n', f(kb), best);
fprintf('Sensitivity drops by 10 dB below about %.0f Hz and above about %.0f Hz\n', fLow, fHigh);
if ~isnan(fLow),  xline(fLow,  'r--'); end         % mark on the plot
if ~isnan(fHigh), xline(fHigh, 'r--'); end         % (NaN = edge not in tested range)

%% 6. Reliability
if nRun > 1
    spread = max(thr, [], 2) - min(thr, [], 2);
    fprintf('Mean spread between runs: %.1f dB\n', mean(spread, 'omitnan'));
end
fprintf('False alarms on silent trials: %d of %d\n', res.nFA, res.nCatch);

%% 7. Discussion
% * The curve is ear + headphone + room together. The WH-1000XM4 has extra
%   bass and a peak around 5-6 kHz, so thresholds there may look better than
%   the ear alone; roll-off at high frequency may look worse.
% * Room noise masks quiet low-frequency tones and raises those thresholds.
% * dBFS is relative: only the shape of the curve is meaningful.
% * Bekesy tracking removes the up/down bias; catch trials check for guessing.

%% 8. Conclusions
% * Threshold vs log(f) was measured at 7 frequencies from 250 Hz to 12 kHz.
% * Typical shape: most sensitive around 2-4 kHz, rising at both ends,
%   steeper at high frequency. The numbers printed in Section 5 give my
%   10 dB edge frequencies.
% * Like H(e^{jw}) of a filter, this curve shows how the ear + headphone
%   system treats each sinusoid, measured one frequency at a time.
