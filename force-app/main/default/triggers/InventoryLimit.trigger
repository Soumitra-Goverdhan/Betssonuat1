trigger InventoryLimit on Item__c (after update) {
	Setting__c s=[Select minOrderEmail__c from Setting__c where name='Main' ][0] ;
    for (Item__c i : Trigger.new) 
    {
		if(i.quantity__c <= i.Minimum_Level__c)
        { 
           
            String body = 'There are '+i.quantity__c+' remaining items with Model Number: '+ i.Model_Number__c+' and description: '+i.Name;
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] add=s.minOrderEmail__c.split(',');
            mail.toAddresses = add;
            mail.setSenderDisplayName('Salesforce Notification');
            mail.setSaveAsActivity(false);
            mail.setSubject('Item Minimum Order Level Reached');
            mail.setPlainTextBody(body);
            
            Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {mail};
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
            
            if (results[0].success) {
                System.debug('The email was sent successfully.');
            } else {
                System.debug('The email failed to send: ' + results[0].errors[0].message);
            }
        }

    }
}