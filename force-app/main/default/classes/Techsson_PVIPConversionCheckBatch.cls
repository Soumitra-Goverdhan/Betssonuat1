public without sharing class Techsson_PVIPConversionCheckBatch  implements Database.Batchable<sObject>,Schedulable{
    
    String pvip_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId();
    String userAccount_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(); 
    String stdAccount_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Standard').getRecordTypeId();
    String ccrm_userId = Central_CRM__c.getOrgDefaults().UserID__c;
    
    public Techsson_PVIPConversionCheckBatch() {
    }
    
     public void execute(SchedulableContext SC) {
        Techsson_PVIPConversionCheckBatch bcb=new Techsson_PVIPConversionCheckBatch();
        Database.executeBatch(bcb,50);
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        String soqlQuery='SELECT ID,recordtypeid,createddate,First_Deposit_Date__c,customerGuid__c,Monthly_Segment__c,Customer_Full_Name__c,BrandName__c,Brand_Name__c,RealmContact__c,OwnerId,AccountId FROM Contact where RecordTypeId=:pvip_RecordTypeId'; 
        soqlQuery +=' AND KAM_Profile__c !=null';		//query fields increased for intro task creation
        soqlQuery +=' AND ZecureContact__c = false';
        soqlQuery +=' AND PVIP_Steps_Completed__c =true';
        soqlQuery +=' AND Managed_PVIP__c = true';
        soqlQuery +=' AND customerGuid__c !=null';
        return Database.getQueryLocator(soqlQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> contacts){  
        Set<String> VIP_SEGMENTS=new Set<String>{System.Label.SEGMENT_VIP_KEYACCOUNT,System.Label.SEGMENT_VIP_DIAMOND};
            List<Contact> tobeUpdated = new List<Contact>();
			List<Contact> tasksToBeCreated = new List<Contact>();
        Date todaysDate = Date.today();
        Integer daysDifference;
        for(Contact objCon:contacts){
            if(objCon.First_Deposit_Date__c != null){
                Date firstDepositDate = objCon.First_Deposit_Date__c.date();
                Integer daysDiff = firstDepositDate.daysBetween(todaysDate);
                daysDifference = daysDiff; 
            }
            else{
                Date createdDateOnly = objCon.CreatedDate.date();
                Integer daysDiff = createdDateOnly.daysBetween(todaysDate);
                daysDifference = daysDiff; 
            }
            
            if(daysDifference != null && daysDifference>=30 && daysDifference<90){
                if(objCon.Monthly_Segment__c ==System.Label.SEGMENT_VIP_KEYACCOUNT || objCon.Monthly_Segment__c ==System.Label.SEGMENT_VIP_DIAMOND){
                    objCon.recordtypeid = userAccount_RecordTypeId;
                    objCon.Is_Managed__c= true;
                    objCon.Is_VIP__c=true;
                    objCon.Converted_To_VIP__c = true;
                    tobeUpdated.add(objCon);
					tasksToBeCreated.add(objCon);
                }
            }
            else if(daysDifference != null && daysDifference>=90){
                if(objCon.Monthly_Segment__c ==System.Label.SEGMENT_VIP_KEYACCOUNT || objCon.Monthly_Segment__c ==System.Label.SEGMENT_VIP_DIAMOND){
                    objCon.recordtypeid = userAccount_RecordTypeId;
                    objCon.Is_Managed__c= true;
                    objCon.Is_VIP__c=true;
                    objCon.Converted_To_VIP__c = true;
                    tobeUpdated.add(objCon);
                    tasksToBeCreated.add(objCon);
                }
                else{
                    objCon.recordtypeid = userAccount_RecordTypeId;
                    objCon.Is_Managed__c= false;
                    objCon.Is_VIP__c=false;
                    objCon.OwnerId = ccrm_userId;
                    tobeUpdated.add(objCon);
                }
            }
            
        }
        
        if(!tobeUpdated.isEmpty())Database.update(tobeUpdated, false);
		if(!tasksToBeCreated.isEmpty())Betsson_Contact_SVC.createTasksOn_VIP_ContactOwnwerChange(tasksToBeCreated);
        
    }
    
    public void finish(Database.BatchableContext BC){
        
    } 
    
}