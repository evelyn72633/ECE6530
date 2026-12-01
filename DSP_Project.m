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

