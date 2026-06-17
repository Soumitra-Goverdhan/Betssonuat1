/**
 * Email services are automated processes that use Apex classes
 * to process the contents, headers, and attachments of inbound
 * email.
 */
global class CreateKAMEmailTasks implements Messaging.InboundEmailHandler {

    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email,Messaging.InboundEnvelope envelope) {

        Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();

        Central_CRM__c ccrmSettings = Central_CRM__c.getOrgDefaults();
        String ccrmUserId = ccrmSettings.UserID__c;
        String ccrmKAMProfileId = ccrmSettings.KAMProfileID__c;

        RecordType__c rtSettings = RecordType__c.getOrgDefaults();
        String recordTypeId = rtSettings.VIP_Standard_Task_RecordTypeID__c;

        String hostname = System.URL.getSalesforceBaseURL().getHost();
        List<Task> tasksToInsert = new List<Task>();

        for (String emailAdd : email.toAddresses) {
            Task t = buildTask(emailAdd, email, ccrmUserId, ccrmKAMProfileId, recordTypeId);
            tasksToInsert.add(t);
        }

        insert tasksToInsert;

        for (Task t : tasksToInsert) {
            processAttachments(email, t, hostname);
        }
        result.success = true;
        return result;
    }

    private Task buildTask(String emailAdd,Messaging.InboundEmail email,String ccrmUserId,String ccrmKAMProfileId,String recordTypeId) {
        Task t;
        String ownerId = ccrmUserId;

        try {
            Contact con = [ SELECT Id, OwnerId, AccountId, Brand_Name__c, KAM_Profile__c FROM Contact WHERE Email = :emailAdd LIMIT 1 ];
            ownerId = con.OwnerId;
            if (con.KAM_Profile__c == ccrmKAMProfileId) ownerId = ccrmUserId;

            t = new Task(
                WhoId = con.Id,
                WhatId = con.AccountId,
                Priority = 'Normal',
                Status = 'Completed',
                Subject = email.subject,
                Source_Platform__c = 'Salesforce',
                Source_Medium__c = 'ApexClass',
                Source_Name__c = 'MarketingEmail',
                Source_ID__c = email.messageId,
                Channel__c = 'Email',
                Communication_Type__c = 'Outbound',
                Completed_Date__c = Datetime.now(),
                RecordTypeId = recordTypeId,
                OwnerId = ownerId,
                Source_User__c = 'KAM',
                Brand__c = con.Brand_Name__c,
                Owner_ID__c = ownerId,
                FromEmailAddress__c = email.fromAddress,
                ActivityDate = Date.today()
            );
        }
        catch (Exception e) {

            t = new Task(
                Description =
                    'Note:\nContact does not exist in Salesforce.\n' +
                    'Email received from: ' + emailAdd +
                    '. Create the Contact and assign appropriately.\n\n' +
                    'Refer to ' + email.subject + '.html for full email.',
                Priority = 'Normal',
                Status = 'Open',
                Subject = email.subject,
                OwnerId = ccrmUserId,
                Source_Platform__c = 'Salesforce',
                Source_Medium__c = 'ApexClass',
                Source_Name__c = 'MarketingEmail',
                Source_ID__c = email.messageId,
                Channel__c = 'Email',
                Communication_Type__c = 'Outbound',
                Completed_Date__c = Datetime.now(),
                RecordTypeId = recordTypeId,
                Source_User__c = 'KAM',
                FromEmailAddress__c = email.fromAddress,
                ActivityDate = Date.today()
            );
        }

        return t;
    }

    private void processAttachments(Messaging.InboundEmail email,Task task,String hostname) {
        String emailHtml = email.htmlBody;

        if (email.binaryAttachments != null) {
            for (Messaging.InboundEmail.BinaryAttachment b : email.binaryAttachments) {
                Attachment a = new Attachment(Name = b.fileName,Body = b.body,ParentId = task.Id,OwnerId = task.OwnerId);
                insert a;
                String cid = 'cid:' + b.fileName;
                if (emailHtml.contains(cid)) {
                    emailHtml = emailHtml.replace(cid,'https://' + hostname + '/servlet/servlet.FileDownload?file=' + a.Id );
                }
            }
        }

        if (email.textAttachments != null) {
            for (Messaging.InboundEmail.TextAttachment tAttach : email.textAttachments) {
                Attachment a = new Attachment(Name = tAttach.fileName,Body = Blob.valueOf(tAttach.body),ParentId = task.Id,OwnerId = task.OwnerId);
                insert a;
            }
        }
        Attachment htmlAttach = new Attachment( OwnerId = task.OwnerId,Name = email.subject + '.html',Body = Blob.valueOf(emailHtml),ParentId = task.Id,ContentType = 'text/html');
        insert htmlAttach;
        task.Email_Attachment_Id__c = htmlAttach.Id;
        update task;
    }
}