module.exports = (lang) => {
  const today = new Date();
  const d = (n) => { const x = new Date(today); x.setDate(x.getDate()+n); return x.toISOString().slice(0,10); };
  let i = 0;
  const b = (itemId, quantity, days) => ({ id: 'demo'+(i++), itemId, quantity, ...(days!=null?{bestBefore:d(days)}:{}), updatedAt: today.toISOString() });
  const batches = [
    b('water_bottle_1_5', 24, 420), b('water_bottle_1_5', 12, 610), b('water_canister_10', lang==='en'?8:1, 300),
    b('pasta_500', 8, 520), b('rice_500', 6, 640), b('oats_500', 3, 12), b('oats_500', 2, 300), b('crispbread_250', 4, 210),
    b('stew_800', 8, 730), b('beans_400', 6, 480), b('fruit_can_400', 4, 390), b('fish_can_200', 4, 560), b('nuts_200', 3, 150), b('oil_1000', 1, 330),
    b('stove', 1), b('gas_cartridge', 6), b('flashlight', 1), b('candles', 10), b('matches', 2), b('batteries_aa', 12), b('powerbank', 1), b('blankets', 2),
    b('crank_radio', 1),
    b('first_aid_kit', 1), b('thermometer', 1), b('toilet_paper', 10), b('soap', 2), b('toilet_bags', 1), b('masks', 10),
    ...['doc_folder','doc_id','doc_certificates','doc_insurance','doc_vaccination','doc_phone_numbers','plan_meeting_point','cash_reserve'].map(x=>b(x,1)),
    ...['bag_ready','bag_first_aid','bag_water','bag_food','bag_light','bag_docs','bag_hygiene'].map(x=>b(x,1)),
  ];
  return { schema:1, onboarded:true, language:lang, household:{adults:2,children:2,babies:0,pets:{},targetDays:10,country: lang==='en'?'us':'de'}, batches, customItems:[], remindersEnabled:true, proPurchased:false };
};
