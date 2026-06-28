from fastapi import FastAPI, UploadFile, File, Form
from google import genai
import PIL.Image
import io
import uvicorn

app = FastAPI()
client = genai.Client(api_key="AIzaSyAig1lCG7psEUS1y_7jZ2jRQguuOWFUKL4")

@app.post("/chef-analiz")
async def chef_analiz(file: UploadFile = File(...), diet: str = Form("Normal"), allergy: str = Form(""), special_note: str = Form("")):
    try:
        image = PIL.Image.open(io.BytesIO(await file.read()))
        prompt = prompt = f"""
Sen profesyonel bir şefsin. Görevin fotoğraftaki malzemeleri kullanarak HEMEN bir yemek tarifi hazırlamaktır.
Kural 1: Seçenek sunma, analiz yapıp bırakma; malzemelere en uygun TEK BİR yemeği seç ve tarifini yaz.
Kural 2: Yanıtına mutlaka '# Yemek Adı' şeklinde bir başlıkla başla.
Kural 3: Malzemeleri, hazırlanış adımlarını ve püf noktalarını detaylıca yaz.
Kullanıcı Bilgileri -> Diyet: {diet}, Alerji: {allergy}, Özel Not: {special_note}.
Markdown formatında, iştah açıcı bir dille yanıt ver.
"""
        response = client.models.generate_content(model="gemini-2.5-flash-lite", contents=[prompt, image])
        return {"analiz": response.text}
    except Exception as e:
        return {"analiz": f"Hata: {str(e)}"}

@app.post("/envanter-menu")
async def envanter_menu(ingredients: str = Form(...), day_count: str = Form("1"), user_prompt: str = Form("")):
    try:
        prompt = f"Malzemeler: {ingredients}. {day_count} günlük yemek planı yap. Not: {user_prompt}."
        response = client.models.generate_content(model="gemini-2.5-flash-lite", contents=prompt)
        return {"analiz": response.text}
    except Exception as e:
        return {"analiz": f"Hata: {str(e)}"}

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8001)