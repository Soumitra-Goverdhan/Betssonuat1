/* 
About
------
Description: Serice class that contains business logic and triggers processings.
Created Date: Oct 2022

History
-------
//correction string & c.Customer_Full_Name__c
Created : Oct 2022 Jyothirmai M

*/
public without sharing class Betsson_Contact_SVC { 
    public static void removeCampaignMembers(Set<ID> contactIdsToRemoveInActiveCampaignMembers){        
        List<CampaignMember> campaignMembersToDelete = [SELECT Id FROM CampaignMember WHERE ContactId = :contactIdsToRemoveInActiveCampaignMembers AND CampaignId IN (SELECT Id FROM Campaign WHERE Status != 'Completed' AND IsActive = true AND RecordType.Name ='VIP Campaigns')];       
        if(!campaignMembersToDelete.isEmpty())Database.delete(campaignMembersToDelete, false);
    }
    
    public static void processContacts(List<Contact> newContacts, Map<Id, Contact> oldContactById) {
        Set<String> contactEmailsToSetValuesOnAccount = new Set<String>();
        List<Contact> defaultValuesOnContacts = new List<Contact>();
        Id userAccount_RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('Users_Accounts').getRecordTypeId();
        Id pvip_RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName().get('PVIP').getRecordTypeId();

        for (Contact c : newContacts) {
            Boolean isUpdateContext = oldContactById != null && oldContactById.containsKey(c.Id);
            Contact oldContact = isUpdateContext ? oldContactById.get(c.Id) : null;
            Boolean isUserOrPvip = c.RecordTypeId == userAccount_RecordTypeId || c.RecordTypeId == pvip_RecordTypeId;
            Boolean recordTypeChanged = isUpdateContext && oldContact.RecordTypeId != c.RecordTypeId;
            Boolean segmentChanged    = isUpdateContext && oldContact.Monthly_Segment__c != c.Monthly_Segment__c;
            Boolean brandChanged      = isUpdateContext && oldContact.Brand_Name__c != c.Brand_Name__c;

           if (c.Email != null && (isUserOrPvip || recordTypeChanged)) {
                contactEmailsToSetValuesOnAccount.add(c.Email);
            }
            if (( (!isUpdateContext) && isUserOrPvip) || (isUpdateContext && (recordTypeChanged || segmentChanged || brandChanged))) {
                defaultValuesOnContacts.add(c);
            }
        }
        Map<Id, String> recordTypeDevNameById = new Map<Id, String>();
        for (Schema.RecordTypeInfo rt : Schema.SObjectType.Contact.getRecordTypeInfos()) {
            if (rt.isAvailable()) recordTypeDevNameById.put(rt.getRecordTypeId(), rt.getDeveloperName());    
        }
        Map<Id, Brand__c> brandMap = getBrands();
        Map<String, Account> accountByEmail = new Map<String, Account>();
        if (!contactEmailsToSetValuesOnAccount.isEmpty()) {
            for (Account a : [SELECT Id, Name, Email__c, Contact_Brand_Groups__c,All_Contacts_Hidden__c, RealmAccount__c FROM Account WHERE Email__c IN :contactEmailsToSetValuesOnAccount]) {
                accountByEmail.put(a.Email__c, a);
            }
        }
        List<Account> accountsToBeCreated = new List<Account>();
        List<Account> accountsToBeUpdated = new List<Account>();
        Central_CRM__c ccrm_settings = Central_CRM__c.getOrgDefaults();
        Id Customer_Account_RecordType_ID = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        for (Contact c : newContacts) {
            if (defaultValuesOnContacts.contains(c)) {
                if (c.Brand_Name__c != null && brandMap.containsKey(c.Brand_Name__c)) {
                    c.Brand_Group__c = brandMap.get(c.Brand_Name__c).Brand_Group__c;
                }
                String devName = recordTypeDevNameById.get(c.RecordTypeId);
                String brandGroup = String.isNotBlank(c.Brand_Group__c) ? c.Brand_Group__c : null;
                String segment = String.isNotBlank(c.Monthly_Segment__c) ? c.Monthly_Segment__c : null;
                if (devName == 'PVIP') {
                    c.Record_Type_Segment_Brand_Group__c = (devName + '_' + brandGroup).toUpperCase();
                } else if (devName == 'Users_Accounts') {
                    c.Record_Type_Segment_Brand_Group__c = (devName + '_' + segment + '_' + brandGroup).toUpperCase();
                }
            }
            if (!contactEmailsToSetValuesOnAccount.contains(c.Email)) {
                continue;
            }
            Boolean hasAccount = c.AccountId != null;
            Boolean existsByEmail = accountByEmail.containsKey(c.Email);
            if (hasAccount) {
                Account acc = new Account(Id = c.AccountId);
                acc.Contact_Brand_Groups__c = mergeBrandGroups(acc.Contact_Brand_Groups__c, c.Brand_Group__c);
                acc.All_Contacts_Hidden__c = false;
                acc.RealmAccount__c = c.RealmContact__c ? true : acc.RealmAccount__c;
                accountsToBeUpdated.add(acc);
            } else if (!existsByEmail) {
                accountsToBeCreated.add(new Account(
                    Email__c = c.Email,
                    Name = (c.FirstName != null ? c.FirstName + ' ' + c.LastName : c.LastName),
                    OwnerId = ccrm_settings.UserID__c,
                    RecordTypeId = Customer_Account_RecordType_ID,
                    Contact_Brand_Groups__c = c.Brand_Group__c,
                    All_Contacts_Hidden__c = false,
                    RealmAccount__c = c.RealmContact__c
                ));
            } else {
                Account acc = accountByEmail.get(c.Email);
                acc.Contact_Brand_Groups__c = mergeBrandGroups(acc.Contact_Brand_Groups__c, c.Brand_Group__c);
                acc.All_Contacts_Hidden__c = false;
                acc.RealmAccount__c = c.RealmContact__c ? true : acc.RealmAccount__c;
                accountsToBeUpdated.add(acc);
            }
        }

        if (!accountsToBeCreated.isEmpty()) {
            Database.insert(accountsToBeCreated, false);
        }
        if (!accountsToBeUpdated.isEmpty()) {
            Database.update(accountsToBeUpdated, false);
        }
        if (!contactEmailsToSetValuesOnAccount.isEmpty()) {
            Map<String, Id> accountIdByEmail = new Map<String, Id>();
            for (Account a : [SELECT Id, Email__c FROM Account WHERE Email__c IN :contactEmailsToSetValuesOnAccount]) {
                accountIdByEmail.put(a.Email__c, a.Id);
            }
            for (Contact c : newContacts) {
                if (c.AccountId == null && c.Email != null && accountIdByEmail.containsKey(c.Email)) {
                    c.AccountId = accountIdByEmail.get(c.Email);
                }
            }
        }
    }

    private static String mergeBrandGroups(String existingValues, String newValue) {
        Set<String> values = new Set<String>();
        if (String.isNotBlank(existingValues)) {
            values.addAll(existingValues.split(';'));
        }
        if (String.isNotBlank(newValue)) {
            values.add(newValue);
        }
        return String.join(new List<String>(values), ';');
    }  
    Public static void postCreatedContactsChatterFeeds(List<Contact> newContacts,Set<Id> contactIds,Set<string> contactEmails){
        List<ConnectApi.BatchInput> batchInputs = new List<ConnectApi.BatchInput>();  
        if((!contactEmails.isEmpty()) && (!contactIds.isEmpty())){
            map<string,List<Contact>> relatedContactsByEmail=getRelatedUserAccounts(contactIds,contactEmails);
            for (Contact c :newContacts){                 
                if(c.Email != null){
                    String emailKey=c.Email.toLowerCase();
                    if(relatedContactsByEmail.containsKey(emailKey)){
                        List<Contact> relatedContacts=relatedContactsByEmail.get(emailKey);
                        for (Contact relCon :relatedContacts){
                            if(relCon.Owner.Receive_New_Brand_Reg_Notification__c){
                                String message = ' #[NewBrandRegistration] Your customer '+ relCon.Name + ' has registered an account on ' + relCon.Brand_Name__r.Name + '.' ;
                                batchInputs.add(new ConnectApi.BatchInput(getConnectFeedItemInput(relCon,message)));
                            }
                        }
                    }
                    
                }
            }
        }
        if((!Test.isRunningTest()) && (!batchInputs.isEmpty())) ConnectApi.ChatterFeeds.postFeedElementBatch(Network.getNetworkId(), batchInputs);  
    }
    Public static void setDateFieldsOnContact(List<Contact> contacts){
        for(Contact c:contacts){
            try{
                if((c.DOB_Number__c != null) && (c.DOB_Number__c.length() == 8))c.DOB__c=Date.newInstance(Integer.valueOf(c.DOB_Number__c.subString(0,4)), Integer.valueOf(c.DOB_Number__c.subString(4,6)), Integer.valueOf(c.DOB_Number__c.subString(6,8)));
            }Catch(Exception e){
                
            }         
        }
    }
    Public static void postUpdatedContactsChatterFeeds(List<Contact> selfExclusionContacts){
        List<ConnectApi.BatchInput> batchInputs = new List<ConnectApi.BatchInput>();        
        for(Contact con : selfExclusionContacts){            
            String message = ' #[SelfExclusion] Your customer '+ con.Name + ' has exited Self-Exclusion.';
            batchInputs.add(new ConnectApi.BatchInput(getConnectFeedItemInput(con,message)));              
        }        
        if((!Test.isRunningTest()) && (!batchInputs.isEmpty())) ConnectApi.ChatterFeeds.postFeedElementBatch(Network.getNetworkId(), batchInputs);
    }
    Public static void postBirthdayContactsChatterFeeds(List<Contact> birthday_Chatter_Posts_Contacts){
        List<ConnectApi.BatchInput> batchInputs = new List<ConnectApi.BatchInput>();        
        for(Contact con : birthday_Chatter_Posts_Contacts){            
            String message = ' #[Birthday] Today is '+ con.Name + 's Birthday! Do not forget to wish them a Happy Birthday!';
            batchInputs.add(new ConnectApi.BatchInput(getConnectFeedItemInput(con,message)));              
        }        
        if((!Test.isRunningTest()) && (!batchInputs.isEmpty())) ConnectApi.ChatterFeeds.postFeedElementBatch(Network.getNetworkId(), batchInputs);
    }
    Public static void createTasksOn_VIP_ContactOwnwerChange(List<Contact> contacts){
        List<Task> introtasks = new List<Task>();                  
        Id VIP_Task_RecordTypeId=Schema.SObjectType.Task.getRecordTypeInfosByName().get('VIP Standard Tasks').getRecordTypeId(); 
        for(Contact c : contacts){                                                          
            Task t = new Task(Category__c='Introduction',RecordTypeId = VIP_Task_RecordTypeId,WhoId = c.Id,Priority = 'High',Status='Open',Brand__c = c.Brand_Name__c,OwnerId = c.OwnerId);
            t.Description = 'A new account has been assigned to your portfolio.';
            t.Subject = 'Intro task for ' + c.Customer_Full_Name__c + ' from ' + c.BrandName__c + ' has been assigned to you.'; 
            t.WhatId = c.AccountId == null? null : c.AccountId;
            t.ActivityDate = Date.today().addDays(3);
            t.RealmTask__c = c.RealmContact__c == true? true:false;
            introtasks.add(t);                                                                                                 
        }
        System.debug(introtasks.size());
        if(!introtasks.isEmpty())insert introtasks; 
    }
    Public static void createCustomerOffBoardingTasks(List<Contact> contacts){
        List<Task> offBoardingTasks = new List<Task>();       
        Map<Id, Contact> contactById = new Map<Id, Contact>(contacts);           
        Id VIP_Task_RecordTypeId=Schema.SObjectType.Task.getRecordTypeInfosByName().get('VIP Standard Tasks').getRecordTypeId(); 
        Set<String> existingTaskKeys=new Set<String>();
        for(Task t:[Select Id,WhoId,ActivityDate,Category__c from Task where  WhoId IN:contactById.keySet() AND RecordTypeId=:VIP_Task_RecordTypeId AND Category__c='OffBoarding']){
            existingTaskKeys.add(t.WhoId+'_'+String.valueOf(t.ActivityDate)+'_'+t.Category__c);
        }
        for(Contact c : contacts){ 
            Date activityDate=c.KAM_Removal_TimeStamp__c.date().addMonths(((!Test.isRunningTest()) ? Integer.valueOf(BatchJob__c.getOrgDefaults().Grace_Period_To_Re_Assign_Non_VIPs__c):1));                                                                      
            String task_Key=c.Id+'_'+String.valueOf(ActivityDate)+'_'+'OffBoarding';
            if(!existingTaskKeys.contains(task_Key)){ 
                Task t = new Task(Category__c='OffBoarding',RecordTypeId = VIP_Task_RecordTypeId,WhoId = c.Id,Priority = 'High',Status='Open',Brand__c = c.Brand_Name__c,OwnerId = c.OwnerId);
                t.Description = c.Name + ' has begun the OffBoarding process. Customer record is being removed on'+ String.valueOf(activityDate);
                t.Subject = c.Name + ' has begun the OffBoarding process.';
                t.WhatId = c.AccountId == null? null : c.AccountId;
                t.ActivityDate = activityDate;
                t.RealmTask__c = c.RealmContact__c == true? true:false;
                offBoardingTasks.add(t);  
            }                                                                                               
        }
        System.debug(offBoardingTasks.size());
        if(!offBoardingTasks.isEmpty()) Database.Insert(offBoardingTasks,false); 
    }
   
    private static map<string,List<Contact>> getRelatedUserAccounts(Set<Id> contactIds,Set<string> contactEmails){
        map<string,List<Contact>> relatedContactsByEmail=new map<string,List<Contact>>();
        for (Contact c :[SELECT OwnerId, Email,Brand_Name__r.Name, Name, AccountId, Owner.Receive_New_Brand_Reg_Notification__c FROM Contact WHERE Email IN :contactEmails AND Id NOT IN:contactIds AND RecordType.Name = 'Users Accounts' AND Accept_Personal_Contact__c != 'No' AND Owner.Name != 'Central CRM API' ]){  
            String emailKey=c.Email.toLowerCase(); 
            if(!relatedContactsByEmail.containsKey(emailKey)){
                relatedContactsByEmail.put(emailKey,new List<Contact>{c});
            }else{
                relatedContactsByEmail.get(emailKey).add(c);
            }
        }         
        return relatedContactsByEmail;    
    }
    private static ConnectApi.FeedItemInput getConnectFeedItemInput(Contact con, String message){
        ConnectApi.FeedItemInput fii = new ConnectApi.FeedItemInput();
        ConnectApi.MentionSegmentInput msi= new ConnectApi.MentionSegmentInput();
        ConnectApi.MessageBodyInput mbi = new ConnectApi.MessageBodyInput();
        ConnectApi.TextSegmentInput textseg = new ConnectApi.TextSegmentInput();
        
        mbi.messageSegments = new List<ConnectApi.MessageSegmentInput>();
        msi.id = con.OwnerId ;
        mbi.messageSegments.add(msi);
        textseg.text = message;
        mbi.messageSegments.add(textseg);
        
        fii.body = mbi;
        fii.feedElementType = ConnectApi.FeedElementType.FeedItem;
        fii.subjectId = con.Id; 
        return fii;                       
    }
    public static Map<Id,Brand__c> getBrands() {
        Map<ID, Brand__c> branbById = new Map<ID, Brand__c>([SELECT Id, Name,Brand_Group__c FROM Brand__c ]);
        return branbById;
    }
   
}