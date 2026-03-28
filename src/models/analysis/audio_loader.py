"""
Audio Loader Module
"""

import librosa
import numpy as np


class AudioLoader:
    
    def __init__(self, target_sr=22050):
        self.target_sr = target_sr
    
    def load_audio(self, file_path):
        """Load audio file and convert to target sample rate"""
        try:
            audio, sr = librosa.load(file_path, sr=self.target_sr)
            
            print(f"Loaded audio: {file_path}")
            print(f"  Duration: {len(audio) / sr:.2f} seconds")
            print(f"  Sample rate: {sr} Hz")
            print(f"  Samples: {len(audio)}")
            
            return audio, sr
        except FileNotFoundError:
            raise FileNotFoundError(f"Audio file not found: {file_path}")
        except Exception as e:
            raise ValueError(f"Error loading audio file: {str(e)}")
    
    def normalize_audio(self, audio):
        """Normalize audio to range [-1, 1]"""
        max_val = np.abs(audio).max()
        return audio / max_val if max_val > 0 else audio
    
    def trim_silence(self, audio, threshold_db=-40):
        """Remove silence from beginning and end"""
        trimmed, _ = librosa.effects.trim(audio, top_db=abs(threshold_db))
        return trimmed
    
    def align_lengths(self, audio1, audio2):
        """Align two audio arrays to same length by padding"""
        max_len = max(len(audio1), len(audio2))
        
        if len(audio1) < max_len:
            audio1 = np.pad(audio1, (0, max_len - len(audio1)))
        if len(audio2) < max_len:
            audio2 = np.pad(audio2, (0, max_len - len(audio2)))
        
        return audio1, audio2