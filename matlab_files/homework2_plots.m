close all

sig  = {x_w, theta_b, v_m};
ylab = {"x_w (m)", "\theta_b (deg)", "v_m (V)"};
ttl  = {"Wheel position", "Body angle", "Motor voltage"};

f = figure('Position', [100 100 800 900]);
for k = 1:3
    s = sig{k};
    if isa(s, 'timeseries')
        t = s.Time;  y = squeeze(s.Data);
    else
        t = s.time;  y = squeeze(s.signals.values);
    end
    subplot(3, 1, k)
    plot(t, y, 'LineWidth', 1.2)
    grid on; ylabel(ylab{k}); title(ttl{k})
end
xlabel("Time (s)")
sgtitle("MinSeg with PID: K_p=-300, K_i=-2, K_d=-3")

exportgraphics(f, "minseg_pid_signals.png", 'Resolution', 300)