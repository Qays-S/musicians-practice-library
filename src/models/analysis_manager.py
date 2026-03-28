"""
Analysis Manager - PyQt Model for Audio Analysis
"""

from PyQt6.QtCore import QObject, pyqtSignal, pyqtSlot, QThread
from .analysis.scorer import PerformanceScorer as PerformanceAnalyzer
from storage.local_storage import LocalStorage
import uuid
from datetime import datetime


class AnalysisWorker(QThread):
    finished = pyqtSignal(object)
    progress = pyqtSignal(str)
    error = pyqtSignal(str)
    
    def __init__(self, reference_path, practice_path):
        super().__init__()
        self.reference_path = reference_path
        self.practice_path = practice_path
    
    def run(self):
        try:
            self.progress.emit("Starting analysis...")
            
            scorer = PerformanceAnalyzer()
            results = scorer.analyze_performance(self.reference_path, self.practice_path)
            
            self.progress.emit("Analysis complete!")
            self.finished.emit(results)
            
        except Exception as e:
            import traceback
            print("Analysis error:")
            print(traceback.format_exc())
            self.error.emit(str(e))


class AnalysisManager(QObject):
    analysisStarted = pyqtSignal()
    analysisProgress = pyqtSignal(str)
    analysisComplete = pyqtSignal('QVariant')
    analysisError = pyqtSignal(str)
    
    def __init__(self):
        super().__init__()
        self.storage = LocalStorage()
        self.current_results = None
        self.current_ref_path = None
        self.current_practice_path = None
        self.worker = None
    
    @pyqtSlot(str, str)
    def startAnalysis(self, reference_path, practice_path):
        print(f"Starting analysis...")
        print(f"  Reference: {reference_path}")
        print(f"  Practice: {practice_path}")
        
        # Store paths for later saving
        self.current_ref_path = reference_path
        self.current_practice_path = practice_path
        
        self.analysisStarted.emit()
        
        self.worker = AnalysisWorker(reference_path, practice_path)
        self.worker.progress.connect(self.analysisProgress.emit)
        self.worker.finished.connect(self._on_analysis_complete)
        self.worker.error.connect(self.analysisError.emit)
        self.worker.start()
    
    def _on_analysis_complete(self, results):
        print("Analysis complete!")
        print(f"  Overall: {results['overall_score']:.1f}")
        print(f"  Pitch: {results['pitch_score']:.1f}")
        print(f"  Timing: {results['timing_score']:.1f}")
        print(f"  Grade: {results['grade']}")
        
        self.current_results = results
        
        # Convert numpy types to Python types and include all details
        clean_results = {
            'overall_score': float(results['overall_score']),
            'pitch_score': float(results['pitch_score']),
            'timing_score': float(results['timing_score']),
            'grade': str(results['grade']),
            'pitch_details': results.get('pitch_details', {}),
            'timing_details': results.get('timing_details', {})
        }
        
        self.analysisComplete.emit(clean_results)
    
    @pyqtSlot(str, str, result=str)
    def saveSession(self, username, instrument):
        """Save current analysis as a session"""
        if not self.current_results:
            print("No results to save!")
            return ""
        
        session_id = str(uuid.uuid4())
        
        # Extract just filenames for display
        ref_filename = self.current_ref_path.split('/')[-1].split('\\')[-1]
        practice_filename = self.current_practice_path.split('/')[-1].split('\\')[-1]
        
        session_data = {
            'session_id': session_id,
            'username': username,
            'timestamp': datetime.now().isoformat(),
            'reference_file': ref_filename,
            'practice_file': practice_filename,
            'reference_path': self.current_ref_path,
            'practice_path': self.current_practice_path,
            'instrument': instrument,
            'overall_score': self.current_results['overall_score'],
            'pitch_score': self.current_results['pitch_score'],
            'timing_score': self.current_results['timing_score'],
            'grade': self.current_results['grade'],
            'pitch_details': self.current_results.get('pitch_details', {}),
            'timing_details': self.current_results.get('timing_details', {})
        }
        
        self.storage.save_session(session_data)
        print(f"Session saved: {session_id}")
        return session_id
