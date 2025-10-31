import { useState } from 'react'
import './App.css'

function App() {
  const [vote, setVote] = useState(null)
  const [status, setStatus] = useState('')

  async function sendVote(voteValue) {
    setStatus('📤 جاري إرسال تصويتك...')
    try {
      const res = await fetch('http://localhost:3000/vote', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ vote: voteValue })
      })
      const data = await res.json()
      setStatus(`✅ تم الإرسال بنجاح! Hash: ${data.txHash}`)
      setVote(voteValue)
    } catch (err) {
      setStatus('❌ فشل في إرسال التصويت')
      console.error(err)
    }
  }

  return (
    <div className="App">
      <h1>🗳️ Base Polls</h1>
      <p>اختر تصويتك:</p>
      <div>
        <button onClick={() => sendVote('yes')}>✅ نعم</button>
        <button onClick={() => sendVote('no')}>❌ لا</button>
      </div>
      <p>{status}</p>
      {vote && <p>لقد صوت بـ: {vote}</p>}
    </div>
  )
}

export default App
