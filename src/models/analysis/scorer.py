"""
Scorer Module - Final Version with 5-Second Windowed Timing
"""

import numpy as np
import librosa
from .audio_loader import AudioLoader
from .pitch_detector import PitchDetector
from .timing_analyzer import TimingAnalyzer


class PerformanceScorer:
    
    def __init__(self, sample_rate=22050):
        self.sample_rate = sample_rate
        self.audio_loader = AudioLoader(target_sr=sample_rate)
        self.pitch_detector = PitchDetector(sample_rate=sample_rate)
        self.timing_analyzer = TimingAnalyzer(sample_rate=sample_rate, window_duration=5.0)
    
    def analyze_performance(self, ref_audio_path, live_audio_path):
        """Full analysis comparing reference to live performance"""
        print("\n=== Starting Performance Analysis ===\n")
        
        print("Loading audio files...")
        ref_audio, sr = self.audio_loader.load_audio(ref_audio_path)
        live_audio, _ = self.audio_loader.load_audio(live_audio_path)
        
        ref_audio = self.audio_loader.normalize_audio(ref_audio)
        live_audio = self.audio_loader.normalize_audio(live_audio)
        
        print("\nAnalyzing pitch...")
        pitch_score, pitch_details = self._analyze_pitch(ref_audio, live_audio)
        
        print("\nAnalyzing timing...")
        timing_score, timing_details = self._analyze_timing(ref_audio, live_audio)
        
        overall_score = self._calculate_overall_score(pitch_score, timing_score)
        
        results = {
            'overall_score': overall_score,
            'pitch_score': pitch_score,
            'timing_score': timing_score,
            'pitch_details': pitch_details,
            'timing_details': timing_details,
            'grade': self._score_to_grade(overall_score)
        }
        
        print("\n=== Analysis Complete ===")
        print(f"Overall Score: {overall_score:.1f}/100")
        print(f"  Pitch: {pitch_score:.1f}/100")
        print(f"  Timing: {timing_score:.1f}/100")
        print(f"Grade: {results['grade']}")
        
        return results
    
    def _analyze_pitch(self, ref_audio, live_audio):
        """Compare pitch accuracy using DTW with octave normalization"""
        ref_pitches, ref_voiced, _ = self.pitch_detector.extract_pitch_track(ref_audio)
        live_pitches, live_voiced, _ = self.pitch_detector.extract_pitch_track(live_audio)
        
        ref_pitches_valid, _, _ = self.pitch_detector.filter_silence(ref_pitches, ref_voiced)
        live_pitches_valid, _, _ = self.pitch_detector.filter_silence(live_pitches, live_voiced)
        
        # ⭐ CRITICAL FIX: Normalize pitches to same octave
        # This prevents octave confusion (C4 vs C5 treated as same note)
        ref_normalized = self.pitch_detector.normalize_to_octave(ref_pitches_valid)
        live_normalized = self.pitch_detector.normalize_to_octave(live_pitches_valid)
        
        if len(ref_normalized) == 0 or len(live_normalized) == 0:
            return 0, {'average_error_cents': 0, 'accurate_notes': 0, 
                    'total_notes': 0, 'accuracy_percentage': 0}
        
        ref_sequence = ref_normalized.reshape(-1, 1)
        live_sequence = live_normalized.reshape(-1, 1)
        
        # Use librosa's DTW
        D, wp = librosa.sequence.dtw(
            X=ref_sequence.T,  # Transpose to (features, time)
            Y=live_sequence.T,
            metric='euclidean'
        )
        path = wp[::-1]  # Reverse path for correct order
        
        print(f"DTW: ref_seq={len(ref_sequence)}, live_seq={len(live_sequence)}, path={len(path)}")
        
        # Calculate pitch errors along aligned path
        pitch_errors = []
        for ref_idx, live_idx in path:
            ref_p = ref_sequence[ref_idx][0]
            live_p = live_sequence[live_idx][0]
            if ref_p > 0 and live_p > 0:
                error = self.pitch_detector.pitch_to_cents(ref_p, live_p)
                pitch_errors.append(abs(error))
        
        print(f"DTW pitch errors calculated: {len(pitch_errors)}")
        
        if pitch_errors:
            acceptable_threshold = 50  # cents (quarter-tone)
            accurate_notes = sum(1 for e in pitch_errors if e <= acceptable_threshold)
            pitch_accuracy = (accurate_notes / len(pitch_errors)) * 100
            avg_error = np.mean(pitch_errors)
            print(f"Average pitch error: {avg_error:.1f} cents")
            
            # Realistic scoring curve for piano playing (with octave normalization)
            # Excellent: 0-20 cents, Very Good: 20-40, Good: 40-70, Fair: 70-120, Poor: >120
            if avg_error <= 20:
                pitch_score = 95 + (20 - avg_error) * 0.25  # 95-100
            elif avg_error <= 40:
                pitch_score = 85 + (40 - avg_error) * 0.5   # 85-95
            elif avg_error <= 70:
                pitch_score = 70 + (70 - avg_error) * 0.5   # 70-85
            elif avg_error <= 120:
                pitch_score = 50 + (120 - avg_error) * 0.4  # 50-70
            else:
                pitch_score = max(0, 50 - ((avg_error - 120) * 0.3))
        else:
            pitch_score = avg_error = accurate_notes = pitch_accuracy = 0
        
        return pitch_score, {
            'average_error_cents': float(avg_error) if pitch_errors else 0,
            'accurate_notes': accurate_notes,
            'total_notes': len(pitch_errors),
            'accuracy_percentage': pitch_accuracy if pitch_errors else 0
        }
    
    def _analyze_timing(self, ref_audio, live_audio):
        """Compare timing accuracy with 5-second windowed approach"""
        ref_onsets, _ = self.timing_analyzer.detect_onsets(ref_audio)
        live_onsets, _ = self.timing_analyzer.detect_onsets(live_audio)
        
        stats = self.timing_analyzer.calculate_timing_statistics(ref_onsets, live_onsets, tolerance=0.15)
        
        # Improved timing score calculation
        accuracy_score = stats['accuracy_percentage']
        mean_error = stats['mean_error']
        
        # Professional: <50ms, Good: 50-100ms, Fair: 100-200ms, Poor: >200ms
        if mean_error <= 50:
            error_penalty = 0
        elif mean_error <= 100:
            error_penalty = (mean_error - 50) * 0.2  # Up to 10 point penalty
        elif mean_error <= 200:
            error_penalty = 10 + (mean_error - 100) * 0.3  # Up to 40 point penalty
        else:
            error_penalty = 40 + (mean_error - 200) * 0.1
        
        timing_score = max(0, min(100, accuracy_score - error_penalty))
        
        print(f"Timing: {stats['matched_notes']}/{stats['total_ref_notes']} notes matched")
        print(f"Average timing error: {mean_error:.1f}ms")
        print(f"Timing score: {timing_score:.1f}/100")
        
        return timing_score, stats
    
    def _calculate_overall_score(self, pitch_score, timing_score, 
                                  pitch_weight=0.7, timing_weight=0.3):
        """Calculate weighted overall score (70% pitch, 30% timing)"""
        return round((pitch_score * pitch_weight) + (timing_score * timing_weight), 1)
    
    def _score_to_grade(self, score):
        """Convert score to letter grade"""
        if score >= 90:
            return 'A'
        elif score >= 80:
            return 'B'
        elif score >= 70:
            return 'C'
        elif score >= 60:
            return 'D'
        else:
            return 'F'
