/**
 * Email services are automated processes that use Apex classes
 * to process the contents, headers, and attachments of inbound
 * email.
 */
global class InboundEmail_ContactTask_SVC implements Messaging.InboundEmailHandler {

    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email,Messaging.InboundEnvelope envelope) {

        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
       try {
            Central_CRM__c ccrmSettings = Central_CRM__c.getOrgDefaults();
            String ccrmUserId = ccrmSettings.UserID__c;
            String ccrmKAMProfileId = ccrmSettings.KAMProfileID__c;
            String Communication_Task_RecordTypeId=Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Communication_Task').getRecordTypeId();
            String hostname = URL.getOrgDomainUrl().getHost();
            Map<Id, Brand__c> domainBrandById=new Map<Id, Brand__c>();
            try {
                String domainName = email.fromAddress.substringAfter('@');
                domainBrandById = new Map<Id, Brand__c>([SELECT Id, Name, Brand_Email_Domains__c FROM Brand__c WHERE Brand_Email_Domains__c includes(:domainName)]);
            } catch (Exception e) {}
            //extract KAM Name from email body ....
            String kamName = getKeyAccountManagerName(email.htmlBody);
            if (kamName == null)kamName = getKeyAccountManagerName(email.plainTextBody);
            KAM_Profile__c KAM_Profile = getKeyAccountManagerProfile(kamName);

            List<Task> tasksToInsert = new List<Task>();
            Set<String> emailToAddresses = new Set<String>(email.toAddresses);
            Map<String, Contact> contactByEmailAddress =getFilteredContacts(emailToAddresses, domainBrandById, KAM_Profile); 
            Set<Id> kamProfileIds_Contacts =new Set<Id>();
            for(Contact c :contactByEmailAddress.values()){
                if(c.KAM_Profile__c!=null)kamProfileIds_Contacts.add(c.KAM_Profile__c);
            }
            Map<Id,KAM_Profile__c> kamProfileById =new Map<Id,KAM_Profile__c>();
            if(!kamProfileIds_Contacts.isEmpty()){
                kamProfileById = new Map<Id, KAM_Profile__c>([SELECT Id,KAM__c FROM KAM_Profile__c WHERE Id IN :kamProfileIds_Contacts]);               
            }    
            Task baseTask = new Task(Priority='Normal', Subject=email.subject,Source_Platform__c='Salesforce', Source_Medium__c='ApexClass',Source_Name__c='MarketingEmail', Source_ID__c=email.messageId,Channel__c='Email', Communication_Type__c='Outbound',Completed_Date__c=Datetime.now(), RecordTypeId=Communication_Task_RecordTypeId,Source_User__c='KAM', FromEmailAddress__c=email.fromAddress,ActivityDate=Date.today());
            for (String emailAdd : email.toAddresses) {
                Contact con = contactByEmailAddress.containsKey(emailAdd)?contactByEmailAddress.get(emailAdd):null ;
                Task newTask = baseTask.clone(false, false, false, false);
                newTask = buildTask(newTask,con,emailAdd, email, ccrmUserId, ccrmKAMProfileId,KAM_Profile,kamProfileById);
                tasksToInsert.add(newTask);
            }

            insert tasksToInsert;

            for (Task t : tasksToInsert) {
                processAttachments(email, t, hostname);
            }
            result.success = true;
        }
        catch (Exception e) {
            logError('InboundEmail_ContactTask_SVC.handleInboundEmail', e.getMessage(), email.htmlBody);
            result.success = false;
        }

        return result;
    }
    private KAM_Profile__c getKeyAccountManagerProfile(String kamName) {
        if (String.isBlank(kamName)) return null;

        try {
            List<KAM_Profile__c> kamList = [SELECT Id, KAM__c FROM KAM_Profile__c WHERE Name = :kamName LIMIT 1];
            return kamList.isEmpty() ? null : kamList[0];
        } catch (Exception e) {
            logError('InboundEmail_ContactTask_SVC.getKeyAccountManagerProfile', e.getMessage(), kamName);
            return null;
        }
    }
    private String getKeyAccountManagerName(String body) {
        try {
            if (String.isBlank(body)) return null;

            Integer startIndex = body.indexOf('KAM-');
            if (startIndex == -1) return null;

            String tail = body.substring(startIndex + 4);
            Integer endIndex = 0;

            for (Integer i = 0; i < tail.length(); i++) {
                if (!tail.substring(i, i + 1).isNumeric()) {
                    endIndex = i;
                    break;
                }
                if (i == tail.length() - 1) endIndex = i + 1;
            }

            return body.substring(startIndex, startIndex + 4 + endIndex);
        }
        catch (Exception e) {
            logError('InboundEmail_ContactTask_SVC.getKeyAccountManagerName', e.getMessage(), body);
            return null;
        }

    }

    private Task buildTask(Task t,Contact con,String emailAdd,Messaging.InboundEmail email,String ccrmUserId,String ccrmKAMProfileId,KAM_Profile__c Preffered_KAM_Profile, Map<Id,KAM_Profile__c> kamProfileById) {
       try {
            Id preffered_kamUserId = (Preffered_KAM_Profile != null ? Preffered_KAM_Profile.KAM__c : null);

            if (con != null) {
                t.WhoId = con.Id;
                t.WhatId = con.AccountId;
                t.Status = 'Completed';
                t.Brand__c = con.Brand_Name__c;

                // Assigning to KAM..
                if (preffered_kamUserId != null) {
                    t.OwnerId = preffered_kamUserId;
                    t.Owner_ID__c = preffered_kamUserId;
                } else {
                    if(con.KAM_Profile__c !=null && kamProfileById.ContainsKey(con.KAM_Profile__c)){
                        Id contact_KamUserId =kamProfileById.get(con.KAM_Profile__c).KAM__c;
                        t.OwnerId = contact_KamUserId;
                        t.Owner_ID__c = contact_KamUserId;
                        
                    }else{
                        t.OwnerId = con.OwnerId;
                        t.Owner_ID__c = con.OwnerId;
                    }
                    
                }
            }
            else {
                t.Status = 'Open';
                if (preffered_kamUserId != null) {
                    t.OwnerId = preffered_kamUserId;
                    t.Owner_ID__c = preffered_kamUserId;
                } else {
                    t.OwnerId = ccrmUserId;
                }

                t.Description =
                    'Note:\nContact does not exist in Salesforce.\n' +
                    'Email received from: ' + emailAdd +
                    '. Create the Contact and assign appropriately.\n\n' +
                    'Refer to ' + email.subject + '.html for full email.';
            }
        }
        catch (Exception e) {
            logError('InboundEmail_ContactTask_SVC.buildTask', e.getMessage(), emailAdd);
        }
        return t;
    }


   private void processAttachments(Messaging.InboundEmail email, Task task, String hostname) {
        try {

            String emailHtml = email.htmlBody;
            List<Attachment> attachments = new List<Attachment>();
            // Collect binary attachments
            if (email.binaryAttachments != null) {
                for (Messaging.InboundEmail.BinaryAttachment b : email.binaryAttachments) {
                    attachments.add(new Attachment(Name = b.fileName,Body = b.body,ParentId = task.Id,OwnerId  = task.OwnerId));
                }
            }

            // Collect text attachments
            if (email.textAttachments != null) {
                for (Messaging.InboundEmail.TextAttachment t : email.textAttachments) {
                    attachments.add(new Attachment(Name = t.fileName,Body = Blob.valueOf(t.body),ParentId = task.Id,OwnerId  = task.OwnerId));
                }
            }
            insert attachments;

            // Replace inline CID references with file URLs
            for (Attachment a : attachments) {
                String cid = 'cid:' + a.Name;
                if (emailHtml.contains(cid)) {
                    emailHtml = emailHtml.replace(cid,'https://' + hostname + '/servlet/servlet.FileDownload?file=' + a.Id );
                }
            }
            // Create HTML version of the email
            Attachment htmlAttachment = new Attachment(OwnerId = task.OwnerId,Name = email.subject + '.html',Body = Blob.valueOf(emailHtml),ParentId    = task.Id,ContentType = 'text/html' );
            insert htmlAttachment;
            // Update task with reference to HTML attachment
            task.Email_Attachment_Id__c = htmlAttachment.Id;
            update task;
        }
        catch (Exception e) {logError('InboundEmail_ContactTask_SVC.processAttachments', e.getMessage(), email.htmlBody);}
    }
   
    private Map<String, Contact> getFilteredContacts(Set<String> emailToAddresses,Map<Id, Brand__c> domainBrandById,KAM_Profile__c KAM_Profile) {
        Map<String, Contact> contactByEmailAddress = new Map<String, Contact>();
        try{
            Set<Id> brandIds = domainBrandById.keySet();
            Id kamId = (KAM_Profile != null ? KAM_Profile.Id : null);
            String contactSOQL = 'SELECT Id, OwnerId, AccountId, Brand_Name__c, KAM_Profile__c, Email FROM Contact WHERE Email IN :emailToAddresses ';
            if (!domainBrandById.isEmpty()) contactSOQL += 'AND Brand_Name__c IN :brandIds ';
           // if (KAM_Profile != null) contactSOQL += 'AND KAM_Profile__c = :kamId ';

            List<Contact> contacts = Database.query(contactSOQL);
            for (Contact c : contacts){
              if(c.KAM_Profile__c==kamId)  contactByEmailAddress.put(c.Email, c);
            } 
            for (Contact c : contacts) {
               if(!contactByEmailAddress.containsKey(c.Email)) contactByEmailAddress.put(c.Email, c);
            }
        } 
        catch (Exception e) {logError('InboundEmail_ContactTask_SVC.getFilteredContacts', e.getMessage(), null);}
        return contactByEmailAddress;
    }
    public void logError(String point, String message, String body) {
        Error_Log__c log = new Error_Log__c( Error_Point__c = point,Error_Message__c = message,Object_Body__c = body);
        Database.DmlOptions opt = new Database.DmlOptions();
        opt.allowFieldTruncation = true;
        Database.insert(log, opt); 
    }
    
}