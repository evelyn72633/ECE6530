function res = run_hearing_test(mode, nRep)
% RUN_HEARING_TEST  Bekesy-style hearing test (threshold vs frequency).
%   res = run_hearing_test('real')        test with your own ears (saves a .mat)
%   res = run_hearing_test('virtual', 3)  simulated listener, 3 runs/frequency
%
% Protocol: one tone per trial. Heard -> next tone 5 dB quieter, not heard ->
% 5 dB louder, so the level moves around the threshold from above and below.
% Threshold = mean of the last 4 of 6 reversals. Frequencies and repeats are
% in random order; about 10 % of trials are silent (catch trials).
% Levels are dB re full scale (relative, not SPL). Start with the volume LOW.

if nargin < 1, mode = 'real'; end
if nargin < 2, nRep = 1; end
virtual = strcmpi(mode, 'virtual');

freqs  = [250 500 1000 2000 4000 8000 12000];  % Hz (7 frequencies)
fs     = 44100;   dur = 1;                 % sampling rate, tone length (s)
startL = -60;  minL = -100;  maxL = -10;   % dBFS (maxL = safety limit)
step   = 5;    nRev = 6;     pCatch = 0.1;

[F, R] = ndgrid(1:numel(freqs), 1:nRep);   % every (frequency, repeat) pair
thr    = nan(numel(freqs), nRep);
nCatch = 0;  nFA = 0;

if ~virtual, input('Volume low, quiet room. Press <Enter> to start ', 's'); end

for k = randperm(numel(F))                 % random order
    f = freqs(F(k));
    if virtual
        ask = @(L) virtual_listener(L, f);
    else
        ask = @(L) hear_sinus(10^(L/20), f, dur, fs);
    end

    L = startL;  dir = 0;  revs = [];  n = 0;
    while numel(revs) < nRev && n < 40
        if rand < pCatch                   % silent catch trial
            nCatch = nCatch + 1;
            nFA = nFA + ask(-Inf);         % "yes" to silence = false alarm
        end
        heard = ask(L);  n = n + 1;
        newDir = 1 - 2*heard;              % heard -> -1 (quieter), else +1
        if dir ~= 0 && newDir ~= dir
            revs(end+1) = L;               %#ok<AGROW> answer flipped here
        end
        dir = newDir;
        L = min(max(L + dir*step, minL), maxL);
    end
    thr(F(k), R(k)) = mean(revs(max(1, end-3):end));   % NaN if no reversal
end

res.freqs   = freqs(:);
res.thr     = thr;                         % one column per run (dBFS)
res.meanThr = mean(thr, 2, 'omitnan');
res.nCatch  = nCatch;
res.nFA     = nFA;
res.date    = datestr(now);

if ~virtual
    save(fullfile(fileparts(mfilename('fullpath')), 'hearing_results.mat'), 'res');
    disp('Saved hearing_results.mat - now run P11_report.m')
end
end
