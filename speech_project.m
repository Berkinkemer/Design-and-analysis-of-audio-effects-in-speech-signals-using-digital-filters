clear;
clc;
close all;

%% 2. Ses Dosyası
[x, Fs] = audioread('dspspeech.wav');

% Stereo ise mono yap
if size(x,2) > 1
    x = mean(x,2);
end

t = (0:length(x)-1)/Fs;

%% 3. Orijinal Sinyal - Zaman Domeni
figure;
plot(t, x);
xlabel('Time (s)');
ylabel('Amplitude');
title('Original Speech Signal - Time Domain');

%% 4. Orijinal Sinyal - Frekans Domeni
N = length(x);
X = abs(fft(x));
f = (0:N-1)*(Fs/N);

figure;
plot(f(1:N/2), X(1:N/2));
xlabel('Frequency (Hz)');
ylabel('Magnitude');
title('Original Speech Signal - Frequency Domain');

%% 5. Orijinal Sinyal - Spectrogram
figure;
spectrogram(x,256,200,256,Fs,'yaxis');
title('Original Speech Spectrogram');

%% 6. Low-Pass Filter
fc_lp = 3000;
[b_lp, a_lp] = butter(4, fc_lp/(Fs/2), 'low');
y_lp = filtfilt(b_lp, a_lp, x);

figure;
subplot(2,1,1)
spectrogram(x,256,200,256,Fs,'yaxis');
title('Original Speech')

subplot(2,1,2)
spectrogram(y_lp,256,200,256,Fs,'yaxis');
title('Low-Pass Filtered Speech');

%% 7. High-Pass Filter
fc_hp = 1000;
[b_hp, a_hp] = butter(4, fc_hp/(Fs/2), 'high');
y_hp = filtfilt(b_hp, a_hp, x);

%% 8. Band-Pass Filter
fc_bp = [300 3400];
[b_bp, a_bp] = butter(4, fc_bp/(Fs/2), 'bandpass');
y_bp = filtfilt(b_bp, a_bp, x);

%% 9. Reverb Efekti
delay_time = 0.25; % saniye
D = round(delay_time * Fs);
alpha = 0.5;

y_reverb = x;

for n = D+1:length(x)
    y_reverb(n) = x(n) + alpha * y_reverb(n-D);
end

y_reverb = y_reverb / max(abs(y_reverb));

%% 10. Sesleri Dinle (TÜM EFEKTLER)
disp('Original Speech');
sound(x, Fs);
pause(6);

disp('Low-Pass Filtered Speech');
sound(y_lp, Fs);
pause(6);

disp('High-Pass Filtered Speech');
sound(y_hp, Fs);
pause(6);

disp('Band-Pass Filtered Speech');
sound(y_bp, Fs);
pause(6);

disp('Reverb Applied Speech');
sound(y_reverb, Fs);

%% 12. Time Domain Karşılaştırması (TÜM SİNYALLER)
figure;

subplot(5,1,1)
plot(t, x);
title('Original Speech - Time Domain');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(5,1,2)
plot(t, y_lp);
title('Low-Pass Filtered - Time Domain');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(5,1,3)
plot(t, y_hp);
title('High-Pass Filtered - Time Domain');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(5,1,4)
plot(t, y_bp);
title('Band-Pass Filtered - Time Domain');
xlabel('Time (s)');
ylabel('Amplitude');

subplot(5,1,5)
plot(t, y_reverb);
title('Reverb Applied - Time Domain');
xlabel('Time (s)');
ylabel('Amplitude');

%% 13. Frequency Domain (FFT) Karşılaştırması
figure;

X_orig = abs(fft(x));
X_lp   = abs(fft(y_lp));
X_hp   = abs(fft(y_hp));
X_bp   = abs(fft(y_bp));
X_rev  = abs(fft(y_reverb));

f = (0:N-1)*(Fs/N);

subplot(5,1,1)
plot(f(1:N/2), X_orig(1:N/2));
title('Original Speech - Frequency Domain');

subplot(5,1,2)
plot(f(1:N/2), X_lp(1:N/2));
title('Low-Pass Filtered - Frequency Domain');

subplot(5,1,3)
plot(f(1:N/2), X_hp(1:N/2));
title('High-Pass Filtered - Frequency Domain');

subplot(5,1,4)
plot(f(1:N/2), X_bp(1:N/2));
title('Band-Pass Filtered - Frequency Domain');

subplot(5,1,5)
plot(f(1:N/2), X_rev(1:N/2));
title('Reverb Applied - Frequency Domain');

%% 11. Spectrogram Karşılaştırması (TÜM SİNYALLER)
figure;

subplot(5,1,1)
spectrogram(x,256,200,256,Fs,'yaxis');
ylim([0 4]);
title('Original Speech');

subplot(5,1,2)
spectrogram(y_lp,256,200,256,Fs,'yaxis');
ylim([0 4]);
title('Low-Pass Filtered Speech');

subplot(5,1,3)
spectrogram(y_hp,256,200,256,Fs,'yaxis');
ylim([0 4]);
title('High-Pass Filtered Speech');

subplot(5,1,4)
spectrogram(y_bp,256,200,256,Fs,'yaxis');
ylim([0 4]);
title('Band-Pass Filtered Speech');

subplot(5,1,5)
spectrogram(y_reverb,256,200,256,Fs,'yaxis');
ylim([0 4]);
title('Reverb Applied Speech');

%% 14. İşlenmiş Seslerin Kaydedilmesi (YENİ EKLENEN KISIM)
audiowrite('original_speech.wav', x, Fs);
audiowrite('lowpass_speech.wav', y_lp, Fs);
audiowrite('highpass_speech.wav', y_hp, Fs);
audiowrite('bandpass_speech.wav', y_bp, Fs);
audiowrite('reverb_speech.wav', y_reverb, Fs);

disp('All processed audio files have been successfully saved.');
