import pandas as pd
import os

script_dir = os.path.dirname(os.path.abspath(__file__))
project_root = os.path.dirname(os.path.dirname(script_dir))
csv_path = os.path.join(project_root, 'data', 'raw', 'dataset_visual_rhyme.csv')
data = pd.read_csv(csv_path, sep=';')

