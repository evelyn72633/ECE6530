function yesno = hear_sinus(amplitude, frequency, duration, samplingRate)
% HEAR_SINUS  Play one pure tone and ask whether it was heard.
%   yesno = true if the listener types y, false for <Enter>.

tt = 0:1/samplingRate:duration;

% 10 ms fade in/out so the start/stop of the tone does not click
n   = round(0.010*samplingRate);
env = ones(size(tt));
env(1:n)         = 0.5*(1 - cos(pi*(0:n-1)/n));
env(end-n+1:end) = env(n:-1:1);

xx = amplitude*env.*cos(2*pi*frequency*tt + rand(1)*2*pi);   % random phase
sound(xx, samplingRate)
pause(duration + 0.2)                                        % wait for the sound

aa = input('Can you hear me now? (<Enter>=no, y=yes) ', 's');
yesno = ~isempty(aa) && upper(aa(1)) == 'Y';
end
