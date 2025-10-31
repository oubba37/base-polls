import 'dotenv/config'
import { privateKeyToAccount } from 'viem/accounts'
import { createWalletClient, http, parseEther } from 'viem'
import { baseSepolia } from 'viem/chains'

// نقرأ المفتاح من ملف .env
const PRIVATE_KEY = process.env.PRIVATE_KEY
const account = privateKeyToAccount(PRIVATE_KEY)

// إنشاء عميل متصل بالشبكة
const client = createWalletClient({
  account,
  chain: baseSepolia,
  transport: http()
})

async function main() {
  console.log('🗳️ بدء إرسال التصويت...')

  try {
    // نرسل معاملة رمزية (بدون قيمة حقيقية)
    const txHash = await client.sendTransaction({
      to: '0x000000000000000000000000000000000000dEaD', // عنوان وهمي (رمزياً يمثل الصندوق)
      value: parseEther('0.00001'), // قيمة صغيرة جداً
      data: '0x766f74653a796573', // "vote:yes" بالهيكس
    })

    console.log('✅ تم إرسال التصويت بنجاح!')
    console.log('🔗 Hash المعاملة:', txHash)
    console.log('يمكنك التحقق منها على BaseScan:')
    console.log(`https://sepolia.basescan.org/tx/${txHash}`)
  } catch (err) {
    console.error('❌ فشل إرسال التصويت:', err)
  }
}

main()
