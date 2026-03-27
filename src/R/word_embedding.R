library(quanteda)
library(tidyverse)
library(readr)
library(ggplot2)
library(textstem)
library(quanteda.textplots)
library(ggpubr)

# Please run this script from the project root directory
data<- read.csv2('data/raw/dataset_visual_rhyme.csv')
art_it <- subset(data, Group == "artist IT")
art_it_corp <- corpus(art_it$Description)
art_sg<- subset(data, Group == "artist SG")
art_sg_corp<- corpus(art_sg$Description)
control<- subset(data, Group == "control")
control_corp<- corpus(control$Description)
scientists<- subset(data, Group == "scientist")
scientists_corp <- corpus (scientists$Description)

docvars(art_it_corp, "trial") <- art_it$Trial
docvars(art_sg_corp, "trial") <- art_sg$Trial
docvars(control_corp, "trial") <- control$Trial
docvars(scientists_corp, "trial") <- scientists$Trial

docvars(art_it_corp, "Response") <- art_it$Response
docvars(art_sg_corp, "Response") <- art_sg$Response
docvars(control_corp, "Response") <- control$Response
docvars(scientists_corp, "Response") <- scientists$Response

docvars(art_it_corp, "Group") <- art_it$Group
docvars(art_sg_corp, "Group") <- art_sg$Group
docvars(control_corp, "Group") <- control$Group
docvars(scientists_corp, "Group") <- scientists$Group

names(art_it_corp)<-paste0("art_it_", names(art_it_corp))
names(art_sg_corp)<-paste0("art_sg_", names(art_sg_corp))
names(control_corp)<-paste0("control_", names(control_corp))
names(scientists_corp)<-paste0("scientists_", names(scientists_corp))


combined_corpus <- art_it_corp + art_sg_corp + control_corp + scientists_corp

# tokens<-quanteda::tokens(combined_corpus)             #WARNING: both quanteda and texstem have tokens() funciton, so it's appropriate to access it through quanteda::tokens
# tokens_sent<-quanteda::tokens(combined_corpus, what = "sentence")

#dfm_raw<-quanteda::dfm(combined_corpus)

# tokens_clean<-quanteda::tokens(combined_corpus,
#                      remove_punct=TRUE,      #remove Unicode punctuation
#                      remove_symbols=TRUE,    #remove Unicode Symbols
#                      remove_numbers=FALSE,   #removes tokens that are entirely numeric, but keeps tokens that start with digits   
#                      remove_url=TRUE,        #remove tokens beginning with http
#                      remove_separators=TRUE, #removes unicode separators (e.g., spaces)
#                      split_hyphens=TRUE,     #turns hyphenated words into two tokens
# ) 
# 
# tokens_pruned<-quanteda::tokens_select(tokens_clean,     #call function to prune tokens
#                              pattern=stopwords(),             #tell the pattern argument to remove Quantedas list of stopwords 
#                              selection = "remove",            #indicate we want to remove tokens that match the above patterns
#                              min_nchar = 3,                   #exclude tokens shorter than 3 characters
#                              case_insensitive = TRUE)         #ignore case when matching patterns
# 
                                  ##textstem::lemmatize_words(tokens_pruned[[1]])##
# tokens_pruned<-tokens_pruned%>%   ##replace tokens with lemmas using the hash_lemmas dictionary
#   quanteda::tokens_replace(pattern = lexicon::hash_lemmas$token,              
#                  replacement = lexicon::hash_lemmas$lemma)

# dfm1<- tokens_pruned%>%   
#   quanteda::tokens_replace(pattern = lexicon::hash_lemmas$token,              
#                            replacement = lexicon::hash_lemmas$lemma) %>% quanteda::dfm()

##dfm_subset(dfm, Group == "artist SG")%>%topfeatures(20)##

dfm_1<-quanteda::tokens(combined_corpus,
remove_punct=TRUE,      #remove Unicode punctuation
remove_symbols=TRUE,    #remove Unicode Symbols
remove_numbers=FALSE,   #removes tokens that are entirely numeric, but keeps tokens that start with digits   
remove_url=TRUE,        #remove tokens beginning with http
remove_separators=TRUE, #removes unicode separators (e.g., spaces)
split_hyphens=TRUE ) %>%     #turns hyphenated words into two tokens 
  quanteda::tokens_select(     #call function to prune tokens
  pattern=stopwords(),             #tell the pattern argument to remove Quantedas list of stopwords 
  selection = "remove",            #indicate we want to remove tokens that match the above patterns
  min_nchar = 3,                   #exclude tokens shorter than 3 characters
  case_insensitive = TRUE) %>%
    quanteda::tokens_replace (pattern = lexicon::hash_lemmas$token,
    replacement = lexicon::hash_lemmas$lemma) %>%
      dfm() 

dfm_subset(dfm_1, Group == "artist IT")
dfm_subset(dfm_1, Group == "artist SG")
dfm_subset(dfm_1, Group == "control")
dfm_subset(dfm_1, Group == "scientist")


tfidf <- dfm_group(dfm_1, groups = Group)%>% dfm_tfidf(scheme_tf = "prop") #calculates term frequency-inverse document frequence. this finds the
                                              ##features that best distinguish between documents. it does so
                                              ## by decreasing the weight of words used frequently and increasing
                                              ## that of words used less frequently. thus, finds words
                                              ## important (common) for one corpus, but rare overall to make them stand out
t(tfidf)%>% dfm_sort(margin="both")  ##transposes and looks at the highest scores in each corpus

tf_art_ita<- t(tfidf[1,])%>% dfm_sort(margin="both", decreasing = T) %>% convert(to="data.frame")
p1 <- tf_art_ita %>%
  slice_head(n = 20) %>%
  ggplot(aes(reorder(doc_id, `artist IT`), `artist IT`, fill = "")) +
  geom_col(show.legend = FALSE) +
  labs(x = NULL, y = "tf-idf") +
  coord_flip() +
  theme_minimal() + 
  ggtitle(label = "Italian artists") +
  scale_fill_manual(values = "red3") +
  theme(plot.title = element_text(hjust = 0.5))

p2<-t(tfidf[2,])%>%
  dfm_sort(margin="both",decreasing=T)%>%
  convert(to="data.frame")%>%
  slice_head(n=20)%>%
  ggplot(aes(reorder(doc_id, `artist SG`), `artist SG`, fill="")) +
  geom_col(show.legend = FALSE) +
  labs(x = NULL, y = "tf-idf") +
  coord_flip() +
  theme_minimal() + 
  ggtitle(label = "Singaporean artists")+
  scale_fill_manual(values="blue1")+
  theme(plot.title = element_text(hjust = 0.5))
p3<-t(tfidf[3,])%>%
  dfm_sort(margin="both",decreasing=T)%>%
  convert(to="data.frame")%>%
  slice_head(n=20)%>%
  ggplot(aes(reorder(doc_id, `control`), `control`, fill="")) +
  geom_col(show.legend = FALSE) +
  labs(x = NULL, y = "tf-idf") +
  coord_flip() +
  theme_minimal() + 
  ggtitle(label = "Controls")+
  scale_fill_manual(values="yellow2")+
  theme(plot.title = element_text(hjust = 0.5))
p4<-t(tfidf[4,])%>%
  dfm_sort(margin="both",decreasing=T)%>%
  convert(to="data.frame")%>%
  slice_head(n=20)%>%
  ggplot(aes(reorder(doc_id, `scientist`), `scientist`, fill="")) +
  geom_col(show.legend = FALSE) +
  labs(x = NULL, y = "tf-idf") +
  coord_flip() +
  theme_minimal() + 
  ggtitle(label = "Scientists")+
  scale_fill_manual(values="orange")+
  theme(plot.title = element_text(hjust = 0.5))

ggarrange(p1,p2,p3,p4)
## word cloud ##
tfidf[1,]%>%
  textplot_wordcloud(min_count = topfeatures(tfidf[1,],100)[[80]], random_order = FALSE, rotation = 0.25,  
                     color = RColorBrewer::brewer.pal(6, "Dark2"))
tfidf[2,]%>%
  textplot_wordcloud(min_count = topfeatures(tfidf[2,],100)[[80]], random_order = FALSE, rotation = 0.25,  
                     color = RColorBrewer::brewer.pal(6, "Dark2"))
tfidf[3,]%>%
  textplot_wordcloud(min_count = topfeatures(tfidf[3,],100)[[80]], random_order = FALSE, rotation = 0.25,  
                     color = RColorBrewer::brewer.pal(6, "Dark2"))
tfidf[4,]%>%
  textplot_wordcloud(min_count = topfeatures(tfidf[4,],100)[[80]], random_order = FALSE, rotation = 0.25,  
                     color = RColorBrewer::brewer.pal(6, "Dark2"))
