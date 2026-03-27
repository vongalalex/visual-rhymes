import pandas as pd
import os
from nltk.tokenize import word_tokenize
from nltk.corpus import stopwords
import string
from nltk.stem import PorterStemmer

# Download NLTK resources
import nltk
nltk.download('punkt')
nltk.download('stopwords')

# Set up paths relative to the script location
script_dir = os.path.dirname(os.path.abspath(__file__))
project_root = os.path.dirname(os.path.dirname(script_dir))

# Read the CSV file with the updated structure
csv_path = os.path.join(project_root, 'data', 'raw', 'visual_rhymes_rows.csv')
data = pd.read_csv(csv_path, sep=';')

# Function to preprocess text
def preprocess_text(text):
    # Check if the text is a string
    if isinstance(text, str):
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
    else:
        # If not a string, return an empty string or handle it based on your needs
        return ''

# Preprocess text for each trial column
for column in data.columns[3:]:
    data[column] = data[column].apply(preprocess_text)

# Create a dictionary to store word frequencies for each participant
word_frequencies_dict = {}

# Iterate over each row (participant)
for index, row in data.iterrows():
    participant = row['Participant']
    group = row['Group']

    # Combine all text for the participant
    all_text = ' '.join(row[column] for column in data.columns[3:])

    # Count word frequencies
    word_freq = nltk.FreqDist(word_tokenize(all_text))

    # Add word frequencies to the dictionary
    if participant not in word_frequencies_dict:
        word_frequencies_dict[participant] = {'Participant': participant, 'Group': group}
    for word, count in word_freq.items():
        word_frequencies_dict[participant][word] = count

# Create a DataFrame from the dictionary
word_frequencies_df = pd.DataFrame(list(word_frequencies_dict.values()))

# Fill NaN values with 0
word_frequencies_df = word_frequencies_df.fillna(0)

# Save the DataFrame to a CSV file
output_path = os.path.join(project_root, 'results', 'tables', 'word_frequencies_per_subject_wide_format.csv')
word_frequencies_df.to_csv(output_path, index=False)

# Display the DataFrame
print("Word Frequencies DataFrame (Wide Format):")
print(word_frequencies_df)
