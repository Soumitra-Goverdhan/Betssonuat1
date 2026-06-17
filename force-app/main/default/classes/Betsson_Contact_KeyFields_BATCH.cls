/* 
About
------
Description: One time job to 
*/
public With Sharing class Betsson_Contact_KeyFields_BATCH implements Database.Batchable<Sobject>,Database.Stateful {
    List<Id> recUpdateFailed=new List<Id>();
    public Database.QueryLocator Start(Database.BatchableContext bc){
    String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
    String pvip_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId();
        String soqlQuery='SELECT Id, RecordTypeId, Brand_Name__c,Brand_Group__c,KAM_Removal_TimeStamp__c,KAM_Assignment_TimeStamp__c, Monthly_Segment__c, Record_Type_Segment_Brand_Group__c FROM Contact '+
            ' WHERE (RecordTypeId=:pvip_RecordTypeId OR RecordTypeId=:userAccount_RecordTypeId) ';
        return Database.getQueryLocator(soqlQuery);      
    }
    public Void execute(Database.BatchableContext bc,List<Contact> contacts){
        try{
            // Map RecordTypeId to DeveloperName
        Map<Id, String> recordTypeDevNameMap = new Map<Id, String>();
        for (Schema.RecordTypeInfo rtInfo : Schema.SObjectType.Contact.getRecordTypeInfos()) {
            if (rtInfo.isAvailable()) {
                recordTypeDevNameMap.put(rtInfo.getRecordTypeId(), rtInfo.getDeveloperName());
            }
        }        
        // Map Brand Id to Brand__c record
        Map<Id, Brand__c> brandMap = Betsson_Contact_SVC.getBrands();
        for (Contact ct : contacts) {
            String developerName = recordTypeDevNameMap.get(ct.RecordTypeId);
           
            // Populate Brand_Group__c from related Brand__c record
            if (ct.Brand_Name__c != null && brandMap.containsKey(ct.Brand_Name__c)) {
                ct.Brand_Group__c = brandMap.get(ct.Brand_Name__c).Brand_Group__c;
            }  
            String bg=ct.Brand_Group__c;
            Boolean isUserAccount = developerName == 'Users_Accounts';
            Boolean validSegment  = isUserAccount ? Betsson_Contact_AssignmentUtility_SVC.isValidSegment(ct, bg) : true;
            if(validSegment && (ct.KAM_Assignment_TimeStamp__c == null )) ct.KAM_Assignment_TimeStamp__c= System.now();
            if(validSegment) ct.KAM_Removal_TimeStamp__c=null;
            if ((!validSegment) && ct.KAM_Removal_TimeStamp__c == null ) ct.KAM_Removal_TimeStamp__c = System.now();      
            if ((!validSegment))  ct.KAM_Profile_Identifier__c = null;
                String brandGroup = String.isNotBlank(ct.Brand_Group__c) ? ct.Brand_Group__c :null;
                if (developerName == 'PVIP') {
                    ct.Record_Type_Segment_Brand_Group__c = (developerName + '_' + brandGroup).toUpperCase();
                } else if (developerName == 'Users_Accounts') {
                    String segment = String.isNotBlank(ct.Monthly_Segment__c) ? ct.Monthly_Segment__c :null;
                    ct.Record_Type_Segment_Brand_Group__c = ( developerName + '_' + segment + '_' + brandGroup).toUpperCase();
                }
        }            
        Database.SaveResult[] results =Database.update(contacts,false); //false is due to avoid failed records and process next batch
        }
        Catch(Exception e){
            System.debug('Batch Error Message :'+e.getMessage());            
        }       
    }
    public Void finish(Database.BatchableContext bc){
        if (!recUpdateFailed.isEmpty()) {
            System.debug('Batch with failures.  Update Failed Contact IDs: ' + recUpdateFailed);
        } else {
            System.debug('Batch completed successfully ');
        }
    }
}