##Plotting PSSM charts##

# Load libraries
if (!requireNamespace("ggrepel", quietly = TRUE) | !requireNamespace("ggforce", quietly = TRUE)) {
  install.packages(c("ggrepel", "ggforce"))
}
library(dplyr)
library(ggplot2)
library(ggrepel)
library(ggforce)

#Run PSSM using PSIblast for RTs of interest using 1) BoMo then 2) TaGu RTs as the query
#Create csv: R2 IDs, corresponding bitscores, common species group, number of N-terminal ZnFs
#For example:
#ID_Code, BoMo, TaGu, ZnF_No, Common.Group
#R2-1_OL, 150, 400, 3, Fish (Bony)

# Load data
df <- read.csv("~/PSSMscores.csv")
str(df)

# Validate columns
required_cols <- c("BoMo", "TaGu", "Common.Group", "ID_Code", "ZnF_No")
if (!all(required_cols %in% colnames(df))) stop("Required columns are missing.")

# Prepare the data
df_filtered <- df %>%
  select( BoMo = BoMo,  TaGu = TaGu, ZnF_No, Common.Group, ID_Code) %>%
#Enter common group you want to plot, e.g. “Fish (Bony)”
  filter(Common.Group %in% c("Common.Group of interest"))
if (nrow(df_filtered) == 0) stop("The filtered data frame is empty.")

#Filter any R2s from the plot if needed 
#Filter the data frame to remove rows where 'label' is in 'labels_to_remove'
df_filtered <- df_filtered %>%
  filter(!Code %in% c("R2-1_Example"))

# Variables for axes
x_var <- "TaGu"
y_var <- "BoMo"
# Create the PSSM plot
ggplot(df_filtered, aes_string(x = x_var, y = y_var, color = "Common.Group")) +
  geom_point(show.legend = FALSE) +  # Remove legend for points
  #geom_point(position = position_jitter(width = 0.2, height = 0.2), show.legend = FALSE) +  # Remove legend for jittered points
  # Draw hulls based on ZnF_No, ignoring Common.Group: this groups and colour codes R2s based on the number of N-terminal zinc fingers and not common species group
  geom_mark_hull(aes(group = ZnF_No, fill = ZnF_No), 
                 concavity = 10, expand = unit(2.5, "mm"), 
                 alpha = 0.15, colour = "black", size = 0.0, show.legend = FALSE) +  # Remove legend for hulls
# Colour code for each species group
  labs(x = x_var, y = y_var) +  # No legend for color and fill
  geom_text_repel(aes(label = Code), size = 3) +
  theme_minimal() +
  theme(
    panel.grid.major = element_line(),
    panel.grid.minor = element_line(),
    axis.line = element_line(color = "black", size = 0.3)  # Keep axis lines
  ) +
  scale_color_manual(values = c(
    "Fish (Bony)" = "#76B49E", "Tunicata" = "#6495EC", "Arthropoda" = "#B196FF",
    "R/Bird" = "#6B8E22", "Echinodermata" = "#4169E1", "R/Snake" = "#FFBF00", 
    "R/Lizard" = "#E97929", "R/Crocodile/Alligator" = "#9ACD31", "Cnidaria" = "#5661D6", 
    "Ctenophora" = "#271F5B", "Fish (Cartilaginous)" = "#87CEEB", "R/Turtle" = "#E0E41D", 
    "Amphibian" = "#008080", "Mollusca" = "#B65090", "Annelida" = "#E08BE0", 
    "Platyhelminthes" = "#DFB0FF", "R/Lizard (Like)" = "#AE3E0D", "Porifera" = "red"
  )) +
  scale_fill_manual(values = c("A" = "#0B8731", "D" = "#2B10FF", "B" = "#FC8D62", "C" = "#FC8D62"))

ggsave(filename = "fishesPSSM.svg", width = 10, height = 10, path = "~/your-path")
