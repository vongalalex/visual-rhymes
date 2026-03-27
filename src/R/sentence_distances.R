library(stringr)
library (text2vec)
library(dplyr)
library(ggplot2)
# Please run this script from the project root directory
data<- read.csv2('data/raw/dataset_visual_rhyme.csv')
art_it <- subset(data, Group == "artist IT")
art_it <- art_it$Description
art_sg<- subset(data, Group == "artist SG")
art_sg<- art_sg$Description
control<- subset(data, Group == "control")
control<- control$Description
scientists<- subset(data, Group == "scientist")
scientists <- scientists$Description


it1 = itoken(art_it, progressbar = FALSE)
it2 = itoken(art_sg, progressbar = FALSE)
it3 = itoken(control, progressbar = FALSE)
it4 = itoken(scientists, progressbar = FALSE)

#createse vocabulary based on whole dataset, maybe it would be better to import the glove vectorized dataset ##
it= itoken(data$Description, progressbar = FALSE)
v = create_vocabulary(it)

v = prune_vocabulary(v, doc_proportion_max = 0.1, term_count_min = 5)
vectorizer = vocab_vectorizer(v)

# glove<- read.csv ("data/external/glove.6B/glove.6B.300d.txt",quote = "", header = FALSE, sep=" ")

dtm1 = create_dtm(it1, glove)
dim(dtm1)

dtm2 = create_dtm(it2, glove)
dim(dtm2)

dtm3 = create_dtm(it3, glove)
dim(dtm3)

dtm4 = create_dtm(it4, glove)
dim(dtm4)

dtm = create_dtm(it, glove)
tfidf = TfIdf$new()
dtm_tfidf = fit_transform(dtm, tfidf)

lsa = LSA$new(n_topics = 100)
dtm_tfidf_lsa = fit_transform(dtm_tfidf, lsa)

d1_d2_tfidf_cos_sim = sim2(x = dtm_tfidf, method = "cosine", norm = "l2")
d1_d2_tfidf_cos_sim[1:2, 1:5]

x = dtm_tfidf_lsa[1:250, ]
y = dtm_tfidf_lsa[251:500, ]
head(pdist2(x = x, y = y, method = "cosine", norm = "l2"))


cos_sim_matrix <- pdist2(x = x, y = y, method = "cosine", norm = "l2")
cos_sim_numeric <- as.matrix(cos_sim_matrix)

# Plot the dissimilarity matrix
image(1 - cos_sim_numeric,  # Using 1 - cos_sim_matrix to convert similarity to dissimilarity
      main = "Dissimilarity Matrix Heatmap",
      xlab = "Group 2", ylab = "Group 1")

#euclidian distance
euclidean_dist_matrix <- pdist2(x = x, y = y, method = "euclidean")
matr <-  as.matrix(euclidean_dist_matrix)
# Plot the Euclidean distance matrix
image(euclidean_dist_matrix,  # Choose your color palette
      main = "Euclidean Distance Matrix Heatmap",
      xlab = "Group 2", ylab = "Group 1")

matrix_1 <-as.matrix(dtm1)
matrix_2 <- as.matrix(dtm2)
m1= dist2(matrix_1, matrix_2,method = "euclidean", norm = "l2")
