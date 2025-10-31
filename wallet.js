import 'dotenv/config'
import { privateKeyToAccount } from 'viem/accounts'
import { createWalletClient, http } from 'viem'
import { baseSepolia } from 'viem/chains' // شبكة Base testnet

// نقرأ المفتاح من ملف .env
const PRIVATE_KEY = process.env.PRIVATE_KEY

if (!PRIVATE_KEY) {
  console.error('❌ لم يتم العثور على PRIVATE_KEY في ملف .env')
  process.exit(1)
}

// تحويل المفتاح إلى حساب
const account = privateKeyToAccount(PRIVATE_KEY)

// إنشاء عميل متصل بالشبكة
const client = createWalletClient({
  account,
  chain: baseSepolia,
  transport: http()
})

console.log('✅ تم الاتصال بالمحفظة بنجاح!')
console.log('📫 عنوان المحفظة هو:', account.address)
