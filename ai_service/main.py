from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import pandas as pd
from typing import List, Dict

app = FastAPI(title="Pusula AI Analyzer")

class TrackingData(BaseModel):
    user_id: str
    expenses: List[Dict]

class AnalysisResponse(BaseModel):
    user_id: str
    feedback: str
    risk_level: str

@app.post("/analyze_spending", response_model=AnalysisResponse)
async def analyze_spending(data: TrackingData):
    # Mocking a Pandas dataframe conversion that might happen in ML preprocessing
    df = pd.DataFrame(data.expenses)
    
    if df.empty:
        return AnalysisResponse(
            user_id=data.user_id,
            feedback="No expenses to analyze yet.",
            risk_level="Low"
        )
        
    try:
        # Dummy "smart intelligence" logic mimicking scikit-learn anomaly detection
        total_spent = df['amount'].sum()
        highest_cat = df.groupby('category')['amount'].sum().idxmax()
        
        advice = f"You are spending most of your money on {highest_cat}."
        risk = "Low"
        
        if total_spent > 5000:
            advice += " Your spending is quite high this period! Consider saving to hit your goals."
            risk = "High"
        else:
            advice += " You are well within a healthy budget threshold."
            
        return AnalysisResponse(
            user_id=data.user_id,
            feedback=advice,
            risk_level=risk
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/healthz")
async def health_check():
    return {"status": "ok"}
