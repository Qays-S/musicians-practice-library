"""
Timing Analyzer Module - 5-Second Windowed Approach
"""

import librosa
import numpy as np


class TimingAnalyzer:
    
    def __init__(self, sample_rate=22050, hop_length=512, tolerance=0.1, window_duration=5.0):
        self.sample_rate = sample_rate
        self.hop_length = hop_length
        self.tolerance = tolerance
        self.window_duration = window_duration  # 5 seconds per window
    
    def detect_onsets(self, audio):
        """Detect when notes start. Returns: (onset_times, onset_frames)"""
        onset_frames = librosa.onset.onset_detect(
            y=audio, sr=self.sample_rate, hop_length=self.hop_length,
            backtrack=True, units='frames'
        )
        
        onset_times = librosa.frames_to_time(onset_frames, sr=self.sample_rate, 
                                              hop_length=self.hop_length)
        return onset_times, onset_frames
    
    def calculate_timing_statistics(self, ref_onsets, live_onsets, tolerance=0.15):
        """
        Calculate timing accuracy using 5-second windowed approach
        This prevents error propagation across long recordings
        """
        if len(ref_onsets) == 0 or len(live_onsets) == 0:
            return self._empty_stats()
        
        # Determine number of windows needed
        max_time = max(ref_onsets[-1] if len(ref_onsets) > 0 else 0,
                      live_onsets[-1] if len(live_onsets) > 0 else 0)
        num_windows = int(np.ceil(max_time / self.window_duration))
        
        print(f"Using {num_windows} windows of {self.window_duration}s each")
        
        all_errors = []
        total_matched = 0
        window_scores = []
        
        # Process each window independently
        for i in range(num_windows):
            window_start = i * self.window_duration
            window_end = (i + 1) * self.window_duration
            
            # Get onsets in this window
            ref_window = ref_onsets[(ref_onsets >= window_start) & (ref_onsets < window_end)]
            live_window = live_onsets[(live_onsets >= window_start) & (live_onsets < window_end)]
            
            if len(ref_window) == 0 or len(live_window) == 0:
                continue
            
            # Align onsets in this window using DTW
            ref_seq = ref_window.reshape(-1, 1)
            live_seq = live_window.reshape(-1, 1)
            
            D, wp = librosa.sequence.dtw(
                X=ref_seq.T,
                Y=live_seq.T,
                metric='euclidean'
            )
            path = wp[::-1]
            
            # Calculate errors for this window
            window_errors = []
            window_matched = 0
            
            for ref_idx, live_idx in path:
                if ref_idx < len(ref_window) and live_idx < len(live_window):
                    ref_time = ref_window[ref_idx]
                    live_time = live_window[live_idx]
                    error = live_time - ref_time
                    
                    if abs(error) <= tolerance:
                        window_errors.append(error)
                        window_matched += 1
            
            if window_errors:
                all_errors.extend(window_errors)
                total_matched += window_matched
                
                # Score this window
                window_mean_error = np.mean(np.abs(np.array(window_errors))) * 1000  # ms
                if window_mean_error <= 50:
                    window_score = 100
                elif window_mean_error <= 100:
                    window_score = 90 - (window_mean_error - 50) * 0.4
                elif window_mean_error <= 200:
                    window_score = 70 - (window_mean_error - 100) * 0.3
                else:
                    window_score = max(0, 40 - (window_mean_error - 200) * 0.1)
                
                window_scores.append(window_score)
        
        # Calculate overall statistics
        if all_errors:
            errors_ms = np.array(all_errors) * 1000
            mean_error = float(np.mean(np.abs(errors_ms)))
            std_error = float(np.std(errors_ms))
            max_early = float(np.min(errors_ms))
            max_late = float(np.max(errors_ms))
        else:
            mean_error = std_error = max_early = max_late = 0
        
        total_ref_notes = len(ref_onsets)
        total_live_notes = len(live_onsets)
        missed_notes = max(0, total_ref_notes - total_matched)
        extra_notes = max(0, total_live_notes - total_matched)
        
        stats = {
            'matched_notes': int(total_matched),
            'missed_notes': int(missed_notes),
            'extra_notes': int(extra_notes),
            'total_ref_notes': int(total_ref_notes),
            'total_live_notes': int(total_live_notes),
            'mean_error': mean_error,
            'std_error': std_error,
            'max_early': max_early,
            'max_late': max_late,
            'accuracy_percentage': float((total_matched / total_ref_notes * 100) if total_ref_notes > 0 else 0),
            'window_scores': window_scores  # For debugging
        }
        
        return stats
    
    def _empty_stats(self):
        """Return empty stats when no onsets detected"""
        return {
            'matched_notes': 0,
            'missed_notes': 0,
            'extra_notes': 0,
            'total_ref_notes': 0,
            'total_live_notes': 0,
            'mean_error': 0,
            'std_error': 0,
            'max_early': 0,
            'max_late': 0,
            'accuracy_percentage': 0,
            'window_scores': []
        }
