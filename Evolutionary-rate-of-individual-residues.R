##Plotting the evolutionary rate of individual residues##

# Load libraries
library(ggplot2)
#Create MSA of aligned RT sequences
#Use IQTree to run site-specific algorithm http://www.iqtree.org/doc/Advanced-Tutorial
#Extract the output file with site rates mapped to individual positions in the MSA

# Define sequence
sequence <- unlist(strsplit("YOUR-RT-SEQ-OF-INTEREST-FROM-MSA", NULL))

# Read site rates from the CSV file
numbers <- read.csv("~/site-rates.csv")

# Set this to TRUE if you want to filter out dashes in MSA, or FALSE if you want to keep
filter_dashes <- TRUE

# Create a data frame mapping positions, residues, and numbers
mapping <- data.frame(
  Position = seq_along(sequence),
  Residue = sequence,
  Number = numbers$Number
)

# Apply the dash filter conditionally
if (filter_dashes) {
  mapping <- mapping %>%
    filter(Residue != "-") %>%
    mutate(Position = seq_along(Residue))
}

# Split residue plot into three rows
mapping <- mapping %>%
  mutate(Group = ceiling(seq_along(Residue) / (n() / 3)))

# Custom colours
subdued_palette <- c("#2F7AC6", "#4D9DC6", "#7EC0B8", "#A7D2A0", "#D1E0A8", "#F2F4B0")

# Plot using ggplot2 
ggplot(mapping, aes(x = Position, y = 1, fill = Number)) +
  geom_tile() +
  geom_text(aes(label = Residue), family = "Courier", size = 3, color = "black") +
  scale_fill_gradientn(colors = subdued_palette) +  # Use custom subdued gradient
  scale_x_continuous(breaks = mapping$Position, labels = mapping$Residue) +
  theme_minimal() +
  theme(
    axis.title.y = element_blank(),
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank(),
    panel.grid = element_blank(),
    axis.text.x = element_text(family = "Courier", size = 5, vjust = 1),
    axis.ticks.x = element_line(),
    axis.title.x = element_text(vjust = -0.5)
  ) +
  facet_wrap(~ Group, nrow = 3, scales = "free_x") +
  labs(title = "Protein Sequence Mapping", x = "Residue", fill = "Number")

ggsave(file = "~/sites.svg")

print(mapping)

