"""
Pitch Detection Module
"""

import librosa
import numpy as np


class PitchDetector:
    
    def __init__(self, sample_rate=22050, hop_length=512, 
                fmin=librosa.note_to_hz('A0'), 
                fmax=librosa.note_to_hz('C8')):
        """
        Args:
            sample_rate: Audio sample rate in Hz (default: 22050)
            hop_length: Samples between frames (default: 512)
            fmin: Minimum frequency (default: 40 Hz)
            fmax: Maximum frequency (default: 2000 Hz)
        """
        self.sample_rate = sample_rate
        self.hop_length = hop_length
        self.fmin = fmin
        self.fmax = fmax
    
    def extract_pitch_track(self, audio):
        """Extract pitch over time using pYIN algorithm"""
        f0, voiced_flag, voiced_probs = librosa.pyin(
            audio,
            fmin=librosa.note_to_hz('A0'),
            fmax=librosa.note_to_hz('C8'),
            sr=self.sample_rate,
            hop_length=self.hop_length
        )
        
        # Replace NaN with 0
        pitch_track = np.nan_to_num(f0, nan=0.0)
        
        # Zero out unvoiced frames
        pitch_track = np.where(voiced_flag, pitch_track, 0)
        
        times = librosa.frames_to_time(
            np.arange(len(pitch_track)),
            sr=self.sample_rate,
            hop_length=self.hop_length
        )
        
        return pitch_track, voiced_probs, times
    
    def filter_silence(self, pitches, voiced_probs, threshold=0.5):
        """Remove silent/unvoiced frames"""
        valid_mask = (pitches > 0) & (voiced_probs > threshold)
        return pitches[valid_mask], voiced_probs[valid_mask], np.where(valid_mask)[0]
    
    def frequency_to_note(self, frequency):
        """Convert Hz to note name (e.g., 440 Hz → A4)"""
        if frequency == 0:
            return "---"
        
        A4 = 440.0
        semitones = round(12 * np.log2(frequency / A4))
        note_names = ['A', 'A#', 'B', 'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#']
        
        return f"{note_names[semitones % 12]}{4 + (semitones + 9) // 12}"
    
    def pitch_to_cents(self, pitch1, pitch2):
        """Calculate pitch difference in cents (100 cents = 1 semitone)"""
        if pitch1 == 0 or pitch2 == 0:
            return 0
        return 1200 * np.log2(pitch2 / pitch1)
    
    def normalize_to_octave(self, pitches):
        """
        Normalize all pitches to the same octave range (octave 4)
        This makes C4 and C5 compare as the same note (just different octaves)
        
        CRITICAL FIX: Prevents octave confusion in piano recordings
        Example: If reference plays C4 (261Hz) and practice plays C5 (523Hz),
                 they're both normalized to C4, so error = 0 cents instead of 1200 cents
        """
        normalized = []
        for freq in pitches:
            if freq > 0:
                # Convert frequency to MIDI note number (e.g., C4 = 60, C5 = 72)
                midi = librosa.hz_to_midi(freq)
                # Extract the note class (0-11: C, C#, D, ... B) and put it in octave 4
                # Examples: MIDI 60 (C4) → 60, MIDI 72 (C5) → 60, MIDI 48 (C3) → 60
                normalized_midi = (midi % 12) + 60
                normalized_freq = librosa.midi_to_hz(normalized_midi)
                normalized.append(normalized_freq)
            else:
                normalized.append(freq)
        return np.array(normalized)
