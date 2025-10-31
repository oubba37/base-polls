import express from 'express'
import cors from 'cors'
import 'dotenv/config'
import { createWalletClient, http, parseEther } from 'viem'
import { baseSepolia } from 'viem/chains'
import { privateKeyToAccount } from 'viem/accounts'

const app = express()
app.use(cors())
app.use(express.json())

const PRIVATE_KEY = process.env.PRIVATE_KEY
const account = privateKeyToAccount(PRIVATE_KEY)

const client = createWalletClient({
  account,
  chain: baseSepolia,
  transport: http()
})

// 📩 استقبال التصويت من الواجهة
app.post('/vote', async (req, res) => {
  const { vote } = req.body
  console.log('📥 تم استقبال تصويت:', vote)

  try {
    // في هذا النموذج، سنرسل معاملة رمزية فقط لإثبات التصويت
    const hash = await client.sendTransaction({
      to: account.address, // فقط نرسلها لأنفسنا (اختبار)
      value: parseEther('0.000001'),
      data: vote === 'yes' ? '0x01' : '0x00'
    })

    console.log('✅ تم إرسال التصويت! Hash:', hash)
    res.json({ success: true, txHash: hash })
  } catch (err) {
    console.error('❌ خطأ أثناء الإرسال:', err)
    res.status(500).json({ success: false, error: err.message })
  }
})

app.listen(3000, () => {
  console.log('🚀 السيرفر يعمل على المنفذ 3000')
})
