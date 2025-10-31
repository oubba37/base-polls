import { createPublicClient, http } from 'viem'
import { baseSepolia } from 'viem/chains'

// إنشاء عميل للاتصال بشبكة Base testnet
const client = createPublicClient({
  chain: baseSepolia,
  transport: http()
})

// اختبار الاتصال
async function checkConnection() {
  try {
    const blockNumber = await client.getBlockNumber()
    console.log('✅ متصل بشبكة Base testnet - رقم آخر بلوك:', blockNumber)
  } catch (err) {
    console.error('❌ فشل الاتصال:', err)
  }
}

checkConnection()




