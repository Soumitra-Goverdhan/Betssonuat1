public class Techsson_HealthCheck implements Database.Batchable<sObject>,schedulable {
    Static String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
    Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
    Boolean sendEmail = false;
  
    
    public void execute(SchedulableContext SC) {
        Techsson_HealthCheck bcb=new Techsson_HealthCheck();
        Database.executeBatch(bcb);
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        System.debug('inside start');
        List<Id> idList = new List<Id>();
        idList.add(ccrm_settings.UserID__c);
        String soqlQuery='SELECT id,lastname from Contact where RecordTypeId=:userAccount_RecordTypeId and CreatedById =:idList and CreatedDate=LAST_N_DAYS:1';
        System.debug('soqlQuery'+soqlQuery);
        List<sObject> sobjList = Database.query(soqlQuery);
        if(sobjList.isEmpty()){
            List<Health_Check__e> sendHC = new List<Health_Check__e>();
            Health_Check__e hc = new Health_Check__e( Send_Email__c=true);
            sendHC.add(hc);
            
            List<Database.SaveResult> results = EventBus.publish(sendHC);
            
            for (Database.SaveResult sr : results) {
                if (sr.isSuccess()) {
                    System.debug('Successfully published event.');
                } else {
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('Error returned: ' + err.getStatusCode() );
                    }
                }
            }
        }
        return Database.getQueryLocator(soqlQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> conRecords){
        
    }
    
    public void finish(Database.BatchableContext bc){
  
    }
}