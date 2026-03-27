import pandas as pd
import os
from nltk.tokenize import word_tokenize
from nltk.corpus import stopwords
from collections import Counter
import string
from nltk.stem import PorterStemmer
import matplotlib.pyplot as plt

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

# Count word frequencies for each group
word_frequencies = {}
for group, group_data in data.groupby('Group'):
    # Combine preprocessed text for the group
    group_text = ' '.join(group_data['preprocessed_text'])
    # Count word frequencies
    word_freq = Counter(group_text.split())
    word_frequencies[group] = word_freq

    # Plot the top 20 words
    plt.figure(figsize=(10, 6))
    plt.bar(*zip(*word_freq.most_common(20)))
    plt.title(f'Top 20 Words - Group {group}')
    plt.xlabel('Words')
    plt.ylabel('Frequency')
    plt.xticks(rotation=45, ha='right')
    plt.tight_layout()
    plt.show()

# Create a DataFrame from word frequencies
word_freq_df = pd.DataFrame(word_frequencies).fillna(0).astype(int).T

# Save the DataFrame to a CSV file
output_path = os.path.join(project_root, 'results', 'tables', 'word_frequencies.csv')
word_freq_df.to_csv(output_path, index=True)

# Display the DataFrame
print("Word Frequencies DataFrame:")
print(word_freq_df)
