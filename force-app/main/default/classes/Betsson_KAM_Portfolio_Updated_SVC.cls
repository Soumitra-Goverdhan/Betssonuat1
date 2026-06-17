public with sharing class Betsson_KAM_Portfolio_Updated_SVC {

    public class Summary {
        @AuraEnabled public Integer total;
        @AuraEnabled public Integer filled;
        @AuraEnabled public Integer empty;
        @AuraEnabled public Decimal percentFilled;
        @AuraEnabled public Decimal percentEmpty;

        public Summary(Integer total, Integer filled) {
            this.total = total;
            this.filled = filled;
            this.empty = total - filled;
            this.percentFilled = total > 0 ? (Decimal)filled / total * 100 : 0;
            this.percentEmpty = 100 - this.percentFilled;
        }
    }

    @AuraEnabled(cacheable=true)
    public static Summary getSummary() {

        List<Account> accs = [
            SELECT Id, KAM_Portfolio_Updated_At__c
            FROM Account
        ];

        Integer total = accs.size();
        Integer filled = 0;

        for (Account a : accs) {
            if (a.KAM_Portfolio_Updated_At__c != null) {
                filled++;
            }
        }

        return new Summary(total, filled);
    }
}