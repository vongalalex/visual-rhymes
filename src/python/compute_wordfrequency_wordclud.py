import pandas as pd
import os
from nltk.tokenize import word_tokenize
from nltk.corpus import stopwords
from collections import Counter
import string
from nltk.stem import PorterStemmer
import matplotlib.pyplot as plt
from wordcloud import WordCloud

# Download NLTK resources
import nltk
nltk.download('punkt')
nltk.download('stopwords')

# Set up paths relative to the script location
script_dir = os.path.dirname(os.path.abspath(__file__))
project_root = os.path.dirname(os.path.dirname(script_dir))

# Read the CSV file
csv_path = os.path.join(project_root, 'data', 'raw', 'dataset_visual_rhyme.csv')
data = pd.read_csv(csv_path, sep=';')

# Function to preprocess text
def preprocess_text(text):
    # Convert to lowercase
    text = text.lower()
    # Remove punctuation
    text = text.translate(str.maketrans("", "", string.punctuation))
    # Tokenize
    tokens = word_tokenize(text)
    # Replace variations
    tokens = [token.replace("colour", "color") for token in tokens]
    # Remove stopwords
    stop_words = set(stopwords.words("english"))
    tokens = [token for token in tokens if token not in stop_words]
    # Stemming (you can also use lemmatization)
    porter = PorterStemmer()
    tokens = [porter.stem(token) for token in tokens]
    # Join tokens into a string
    return ' '.join(tokens)

# Add a new column with preprocessed text
data['preprocessed_text'] = data['Description'].apply(preprocess_text)

# Generate word clouds for each group
for group, group_data in data.groupby('Group'):
    # Combine preprocessed text for the group
    group_text = ' '.join(group_data['preprocessed_text'])

    # Generate the word cloud
    wordcloud = WordCloud(width=800, height=400, background_color='white').generate(group_text)

    # Plot the word cloud
    plt.figure(figsize=(10, 6))
    plt.imshow(wordcloud, interpolation='bilinear')
    plt.title(f'Word Cloud - Group {group}')
    plt.axis('off')
    plt.show()
