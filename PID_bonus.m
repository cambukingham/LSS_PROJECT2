
clc;
clear;
close all;

%% 1.  nacelle dynamics

J = 1;
B = 1;

G = tf(1,[J B 0]);

%% 2.  initial PID gains

Kp0 = input('Enter initial proportional gain Kp: ');
Ki0 = input('Enter initial integral gain Ki: ');
Kd0 = input('Enter initial derivative gain Kd: ');

%% 3. Define gain variations

% Change proportional gain
Kp_values = Kp0 * [0.5 0.75 1 1.25 1.5];

% Change integral gain
Ki_values = Ki0 * [0.5 0.75 1 1.25 1.5];

% Change derivative gain
Kd_values = Kd0 * [0.5 0.75 1 1.25 1.5];

%% 4. Proportional gain simulations

figure;
hold on;
grid on;

for i = 1:length(Kp_values)

    C = pid(Kp_values(i),Ki0,Kd0);
    T = feedback(C*G,1);

    step(T);

end

title('Effect of Proportional Gain (Kp)');
xlabel('Time (seconds)');
ylabel('Nacelle Position');
legend('0.5 Kp','0.75 Kp','Kp','1.25 Kp','1.5 Kp');

%% 5. Integral gain simulations

figure;
hold on;
grid on;

for i = 1:length(Ki_values)

    C = pid(Kp0,Ki_values(i),Kd0);
    T = feedback(C*G,1);

    step(T);

end

title('Effect of Integral Gain (Ki)');
xlabel('Time (seconds)');
ylabel('Nacelle Position');
legend('0.5 Ki','0.75 Ki','Ki','1.25 Ki','1.5 Ki');

%% 6. Derivative gain simulations

figure;
hold on;
grid on;

for i = 1:length(Kd_values)

    C = pid(Kp0,Ki0,Kd_values(i));
    T = feedback(C*G,1);

    step(T);

end

title('Effect of Derivative Gain (Kd)');
xlabel('Time (seconds)');
ylabel('Nacelle Position');
legend('0.5 Kd','0.75 Kd','Kd','1.25 Kd','1.5 Kd');

%% 7. Display performance information

disp('Baseline PID performance:');

C0 = pid(Kp0,Ki0,Kd0);
T0 = feedback(C0*G,1);

if isstable(T0)
    info = stepinfo(T0);
    disp(info);
else
    disp('Baseline system is unstable.');
end
