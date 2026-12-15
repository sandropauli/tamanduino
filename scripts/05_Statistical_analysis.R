# ==============================================================================
# Script: 05_Statistical_analysis
# Project: Thermal stability of termite mounds across vegetation
#          gradients in the Cerrado (Tamanduino)
#
# Kathleen Mahra, Kathleen Sena, Matheus Siebra, Sandro Pauli, Sofia Schirmer
#
# This script evaluates the effects of vegetation cover and termite mound
# volume on thermoregulation.
#
# Section 1 evaluates the effect of vegetation cover:
# - Canopy cover vs. thermal damping ratio
# - Understory cover vs. thermal damping ratio
# - Canopy cover vs. daily mean absolute temperature difference
# - Understory cover vs. daily mean absolute temperature difference
#
# Section 2 evaluates the effect of termite mound volume:
# - Mound volume vs. thermal damping ratio
# - Mound volume vs. daily mean absolute temperature difference
#
# Statistical models:
# - Beta regression for the thermal damping ratio (a proportion in (0, 1)).
# - Linear regression for the daily mean absolute temperature difference.
#
# Response variables:
# damping_ratio:    amp_T2 / amp_T1 (internal / external amplitude).
# abs_delta_T_mean: daily mean of |T1 - T2| (°C).
#
# Explanatory variables:
# canopy_cover:     canopy cover (%).
# understory_cover: understory cover (%).
# mound_volume_L:   termite mound volume (litres).
#
# vegetation_type distinguishes Open_cerrado from Gallery_forest, and
# mound_id labels each mound in the plots.
#
# Input:  outputs/final_data.csv (from script 04)
# Output: figures/Fig1_Damping_vs_Cover.png
#         figures/Fig2_Mean_Abs_DeltaT_vs_Cover.png
#         figures/Fig3_Mound_Volume_Effect.png
#
# Run from the repository root.
# ==============================================================================

# Loading packages
library(ggplot2)
library(ggrepel)
library(patchwork)
library(betareg)
library(readr)
set.seed(42) # reproducible label placement (ggrepel)

# Final dataset produced by script 04
data_final <- read_csv("outputs/final_data.csv", show_col_types = FALSE)
dir.create("figures", showWarnings = FALSE)

# Global aesthetic settings
env_colors   <- c("Open_cerrado" = "#d95f02", "Gallery_forest" = "#2ca02c")
env_labels <- c("Open_cerrado" = "Open cerrado", "Gallery_forest" = "Gallery forest")
env_shapes  <- c("Open_cerrado" = 16, "Gallery_forest" = 17)


# ==============================================================================
# Analysis 1: EFFECT OF VEGETATION COVER (CANOPY AND UNDERSTORY) on thermal damping
# ==============================================================================

# --- 1.1 Thermal Damping Ratio ~ canopy cover ---
m1_beta <- betareg(damping_ratio ~ canopy_cover, data = data_final)
summary_m1 <- summary(m1_beta)

m2_beta <- betareg(damping_ratio ~ understory_cover, data = data_final)
summary_m2 <- summary(m2_beta)

p1_val <- summary_m1$coefficients$mean["canopy_cover", "Pr(>|z|)"]
r1_sq  <- summary_m1$pseudo.r.squared

p2_val <- summary_m2$coefficients$mean["understory_cover", "Pr(>|z|)"]
r2_sq  <- summary_m2$pseudo.r.squared

label_m1 <- paste0("Beta Regression\nPseudo-R² = ", round(r1_sq, 3), "\np = ", ifelse(p1_val < 0.001, "< 0.001", round(p1_val, 3)))
label_m2 <- paste0("Beta Regression\nPseudo-R² = ", round(r2_sq, 3), "\np = ", ifelse(p2_val < 0.001, "< 0.001", round(p2_val, 3)))

p1_damp_canopy <- ggplot(data_final, aes(x = canopy_cover, y = damping_ratio)) +
  geom_smooth(method = "glm", method.args = list(family = quasibinomial), se = TRUE, color = "gray30", fill = "gray80", alpha = 0.4) +
  geom_point(aes(color = vegetation_type, shape = vegetation_type), size = 3.5, alpha = 0.85) +
  geom_text_repel(aes(label = mound_id), size = 3.5, show.legend = FALSE) +
  annotate("text", x = Inf, y = Inf, label = label_m1, hjust = 1.1, vjust = 1.2, size = 3.8, fontface = "italic") +
  scale_color_manual(values = env_colors, labels = env_labels) +
  scale_shape_manual(values = env_shapes, labels = env_labels) +
  labs(x = "Canopy Cover (%)", y = expression("Thermal Damping"), color = "Vegetation", shape = "Vegetation") +
  theme_classic(base_size = 13)

p2_damp_understory <- ggplot(data_final, aes(x = understory_cover, y = damping_ratio)) +
  geom_smooth(method = "glm", method.args = list(family = quasibinomial), se = TRUE, color = "gray30", fill = "gray80", alpha = 0.4) +
  geom_point(aes(color = vegetation_type, shape = vegetation_type), size = 3.5, alpha = 0.85) +
  geom_text_repel(aes(label = mound_id), size = 3.5, show.legend = FALSE) +
  annotate("text", x = Inf, y = Inf, label = label_m2, hjust = 1.1, vjust = 1.2, size = 3.8, fontface = "italic") +
  scale_color_manual(values = env_colors, labels = env_labels) +
  scale_shape_manual(values = env_shapes, labels = env_labels) +
  labs(x = "Understory Cover (%)", y = NULL, color = "Vegetation", shape = "Vegetation") +
  theme_classic(base_size = 13)

fig_damping_beta <- p1_damp_canopy + p2_damp_understory + 
  plot_layout(guides = "collect") + 
  plot_annotation(tag_levels = "A") &
  theme(legend.position = "bottom")

ggsave("figures/Fig1_Damping_vs_Cover.png", plot = fig_damping_beta, width = 10, height = 5, dpi = 300)


# --- Mean Absolute Delta T  ~ canopy cover ---
m1_delta <- lm(abs_delta_T_mean ~ canopy_cover, data = data_final)
summary_m1_delta <- summary(m1_delta)

m2_delta <- lm(abs_delta_T_mean ~ understory_cover, data = data_final)
summary_m2_delta <- summary(m2_delta)

p1_val_d <- summary_m1_delta$coefficients[2, 4]
r1_sq_d  <- summary_m1_delta$r.squared

p2_val_d <- summary_m2_delta$coefficients[2, 4]
r2_sq_d  <- summary_m2_delta$r.squared

label_m1_d <- paste0("R² = ", round(r1_sq_d, 3), "\np = ", ifelse(p1_val_d < 0.001, "< 0.001", round(p1_val_d, 3)))
label_m2_d <- paste0("R² = ", round(r2_sq_d, 3), "\np = ", ifelse(p2_val_d < 0.001, "< 0.001", round(p2_val_d, 3)))

p1_delta_canopy <- ggplot(data_final, aes(x = canopy_cover, y = abs_delta_T_mean)) +
  geom_smooth(method = "lm", se = TRUE, color = "gray30", fill = "gray80", alpha = 0.4) +
  geom_point(aes(color = vegetation_type, shape = vegetation_type), size = 3.5, alpha = 0.85) +
  geom_text_repel(aes(label = mound_id), size = 3.5, show.legend = FALSE) +
  annotate("text", x = Inf, y = Inf, label = label_m1_d, hjust = 1.1, vjust = 1.2, size = 3.8, fontface = "italic") +
  scale_color_manual(values = env_colors, labels = env_labels) +
  scale_shape_manual(values = env_shapes, labels = env_labels) +
  labs(x = "Canopy Cover (%)", y = expression("|" * Delta * "T" * "| Daily Mean (°C)"), color = "Vegetation", shape = "Vegetation") +
  theme_classic(base_size = 13)

p2_delta_understory <- ggplot(data_final, aes(x = understory_cover, y = abs_delta_T_mean)) +
  geom_smooth(method = "lm", se = TRUE, color = "gray30", fill = "gray80", alpha = 0.4) +
  geom_point(aes(color = vegetation_type, shape = vegetation_type), size = 3.5, alpha = 0.85) +
  geom_text_repel(aes(label = mound_id), size = 3.5, show.legend = FALSE) +
  annotate("text", x = Inf, y = Inf, label = label_m2_d, hjust = 1.1, vjust = 1.2, size = 3.8, fontface = "italic") +
  scale_color_manual(values = env_colors, labels = env_labels) +
  scale_shape_manual(values = env_shapes, labels = env_labels) +
  labs(x = "Understory Cover (%)", y = NULL, color = "Vegetation", shape = "Vegetation") +
  theme_classic(base_size = 13)

fig_abs_delta_t <- p1_delta_canopy + p2_delta_understory + 
  plot_layout(guides = "collect") + 
  plot_annotation(tag_levels = "A") &
  theme(legend.position = "bottom")

ggsave("figures/Fig2_Mean_Abs_DeltaT_vs_Cover.png", plot = fig_abs_delta_t, width = 10, height = 5, dpi = 300)


# ==============================================================================
# Analysis 2: EFFECT OF TERMITE MOUND VOLUME (THERMAL DAMPING + DELTA T)
# ==============================================================================

# --- Thermal Damping Ratio ~ Mound Volume  ---
m1_beta_vol <- betareg(damping_ratio ~ mound_volume_L, data = data_final)
summary_m1_vol <- summary(m1_beta_vol)

p1_val_vol <- summary_m1_vol$coefficients$mean["mound_volume_L", "Pr(>|z|)"]
r1_sq_vol  <- summary_m1_vol$pseudo.r.squared

label_m1_vol <- paste0("Beta Regression\nPseudo-R² = ", round(r1_sq_vol, 3), "\np = ", ifelse(p1_val_vol < 0.001, "< 0.001", round(p1_val_vol, 3)))

p1_damp_volume <- ggplot(data_final, aes(x = mound_volume_L, y = damping_ratio)) +
  geom_smooth(method = "glm", method.args = list(family = quasibinomial), se = TRUE, color = "gray30", fill = "gray80", alpha = 0.4) +
  geom_point(aes(color = vegetation_type, shape = vegetation_type), size = 3.5, alpha = 0.85) +
  geom_text_repel(aes(label = mound_id), size = 3.5, show.legend = FALSE) +
  annotate("text", x = Inf, y = Inf, label = label_m1_vol, hjust = 1.1, vjust = 1.2, size = 3.8, fontface = "italic") +
  scale_color_manual(values = env_colors, labels = env_labels) +
  scale_shape_manual(values = env_shapes, labels = env_labels) +
  labs(
    x = expression("Termite Mound Volume (L)"),
    y = expression("Thermal Damping"),
    color = "Vegetation", shape = "Vegetation"
  ) +
  theme_classic(base_size = 13)


# --- Mean Absolute Delta T ~ Mound Volume ---
m_delta_vol <- lm(abs_delta_T_mean ~ mound_volume_L, data = data_final)
summary_m_vol <- summary(m_delta_vol)

p_val_vol <- summary_m_vol$coefficients["mound_volume_L", "Pr(>|t|)"]
r_sq_vol  <- summary_m_vol$r.squared

label_delta_vol <- paste0("R² = ", round(r_sq_vol, 3), "\np = ", ifelse(p_val_vol < 0.001, "< 0.001", round(p_val_vol, 3)))

p2_delta_volume <- ggplot(data_final, aes(x = mound_volume_L, y = abs_delta_T_mean)) +
  geom_smooth(method = "lm", se = TRUE, color = "gray30", fill = "gray80", alpha = 0.4) +
  geom_point(aes(color = vegetation_type, shape = vegetation_type), size = 3.5, alpha = 0.85) +
  geom_text_repel(aes(label = mound_id), size = 3.5, show.legend = FALSE) +
  annotate("text", x = Inf, y = Inf, label = label_delta_vol, hjust = 1.1, vjust = 1.2, size = 3.8, fontface = "italic") +
  scale_color_manual(values = env_colors, labels = env_labels) +
  scale_shape_manual(values = env_shapes, labels = env_labels) +
  labs(
    x = expression("Termite Mound Volume (L)"),
    y = expression("|" * Delta * "T" * "| Daily Mean (°C)"),
    color = "Vegetation", shape = "Vegetation"
  ) +
  theme_classic(base_size = 13)

fig_volume <- p1_damp_volume + p2_delta_volume + 
  plot_layout(guides = "collect") + 
  plot_annotation(tag_levels = "A") &
  theme(legend.position = "bottom")

print(fig_volume)

ggsave("figures/Fig3_Mound_Volume_Effect.png", plot = fig_volume, width = 10, height = 5, dpi = 300)
