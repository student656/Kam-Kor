from flask import Flask, request, jsonify
from flask_cors import CORS
import requests

app = Flask(__name__)
CORS(app)

@app.route('/send-sms', methods=['POST'])
def send_sms():
    data = request.get_json()
    print('Получен запрос:', data)

    try:
        xml_body = f"""<?xml version="1.0" encoding="UTF-8"?>
<message>
    <login>{data['login']}</login>
    <pwd>{data['password']}</pwd>
    <id>1</id>
    <sender>{data['sender']}</sender>
    <text>{data['message']}</text>
    <phones>
        <phone>{data['phones'][0]}</phone>
    </phones>
</message>"""

        response = requests.post(
            'https://smspro.nikita.kg/api/message',
            data=xml_body.encode('utf-8'),
            headers={'Content-Type': 'application/xml'},
            timeout=10
        )
        
        print('Ответ Nikita:', response.status_code, response.text)
        
        if '<status>0</status>' in response.text:
            return jsonify({'status': 0, 'message': 'SMS отправлено!'})
        elif '<status>2</status>' in response.text:
            return jsonify({'status': 2, 'message': 'Неверный логин или пароль'})
        elif '<status>4</status>' in response.text:
            return jsonify({'status': 4, 'message': 'Недостаточно средств'})
        else:
            return jsonify({'status': 1, 'message': response.text})

    except Exception as e:
        print('Ошибка:', str(e))
        return jsonify({'status': -1, 'error': str(e)}), 500

if __name__ == '__main__':
    app.run(port=8080, debug=True)