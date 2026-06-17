public class KAMOrders {
    
    public List<MOrder__c> pendingOrders {get;set;}
    public String ordId{
        get;
        set {
            ordId = value;
        }
    }
    public KAMOrders(ApexPages.StandardController cont) {
        
        pendingOrders =getOrders();
    }
    
    private List<MOrder__c> selectByName(String objectName,  String additionalFilters){
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe()
                                                  .get(objectName).getDescribe().fields.getMap().keySet());
        String fields = String.join(fieldList,',');
        
        return (List<MOrder__c>)Database.query(
            'SELECT '+fields+' FROM '+objectName+ ' '+additionalFilters
        );
    } 
    
    private List<MOrder__c> getOrders(){
        List<PermissionSetAssignment> permission=[SELECT PermissionSetId FROM PermissionSetAssignment WHERE AssigneeId= :UserInfo.getUserId() AND PermissionSet.Name = 'Merchandising_Administrator'];
        List<MOrder__c> orders;
        if(permission.size()>0){
            orders= (List<MOrder__c> )selectByName('MOrder__c', 'where status__c=\'pending\'' );
        }
        else
        {
            List<User> kamList = [SELECT Id, Name 
                                  FROM User 
                                  WHERE ManagerId = :UserInfo.getUserId()
                                  ORDER BY Name ASC];
            
            String clause= '';
            if(kamList.size()>0)
            {
                for(User kam : kamList)
                {
                    clause=clause+'\''+ kam.id+'\',';
                }           
                clause=clause.removeEnd(',') +')';
                
                orders= (List<MOrder__c> )selectByName('MOrder__c', 'where status__c=\'pending\' and KAM__c in ('+clause);
            }
        }
        
        return orders;
    }
    
    public void approveOrder()
    {
        for (MOrder__c o : pendingOrders){
            if (o.Id == ordId){
                update o;
            }
        }
        
        Setting__c s=[Select orderEmail__c from Setting__c where name='Main' ][0] ;
        MOrder__c ord= [select status__c, shipping_address__c, customer__r.name, cart__c, cart__r.id, kam__c, kam__r.firstname, kam__r.lastname, kam__r.name, kam__r.email, total__c, name from MOrder__c where Id=:ordId];
        ord.Status__c='Approved';
        ord.Approved_Rejected_by__c=UserInfo.getUserId();
        cart__c cart= ord.cart__r;
        ord.cart__r=null;
        ord.Cart__c=null;
        update ord;
        delete cart;
        
        List<Supplier__c> supplier= [select name,email__c,GDPR_Approved__c from supplier__c ];
        for(Supplier__c supp : supplier)
        {
            Boolean sendEmail=false;
            string ordbody= 'A new Order has been created with the following details: \n\n';
            ordbody+='Customer: '	+ord.customer__r.Name 		+'\n\n';
            ordbody+='Address: ' 	+ord.shipping_address__c	+'\n\n';
            ordbody+='Order: \n\n';
            List<OrderItem__c> orditems= [select item__c,Item__r.item_type__c, Item__r.item_type__r.name, item__r.size__c, item__r.name,item__r.supplier__c, item__r.model_number__c, item__r.colour__c, item__r.availableQty__c, item__r.quantity__c, quantity__c from OrderItem__c where Order__c=: ordId and item__r.supplier__c=:supp.Id];
            for (OrderItem__c oi : orditems)
            {
                sendEmail=true;
                oi.item__r.quantity__c = oi.item__r.quantity__c - oi.Quantity__c;
                ordbody+='Model Number: ' 	+ oi.Item__r.model_number__c	+'\n';
                ordbody+='Description: '	+ oi.Item__r.name			+'\n';
                if(oi.Item__r.item_type__r.name=='Clothing')
                {
                    ordbody+='Size: '	+ oi.Item__r.size__c			+'\n';
                    ordbody+='Colour: ' + oi.Item__r.colour__c			+'\n';
                }
                ordbody+='Quantity: '  	+ oi.quantity__c			+'\n\n';
                update oi.item__r;
            }      
            
            if(sendEmail==true)
            {
                String[] add=s.orderEmail__c.split(',');
                
                ordbody+='Thanks and Regards,\nBetsson Group. \n\nFor further information, kindly contact '+s.orderEmail__c;
                Messaging.SingleEmailMessage ordmail = new Messaging.SingleEmailMessage();
                if(supp.GDPR_Approved__c == true)
                {
                    add.add(supp.email__c);
                    ordmail.toAddresses = add;
                }
                else{
                    ordmail.toAddresses =add;
                }
                
                ordmail.ccAddresses=new String[] {ord.kam__r.email};
                    ordmail.setSenderDisplayName('Salesforce Notification');
                ordmail.setSaveAsActivity(false);
                ordmail.setSubject('New Merchandising Order');
                ordmail.setPlainTextBody(ordbody);
                
                Messaging.SingleEmailMessage[] ordmessages =   new List<Messaging.SingleEmailMessage> {ordmail};
                    Messaging.SendEmailResult[] ordresults = Messaging.sendEmail(ordmessages);
                
                if (ordresults[0].success) {
                    System.debug('The email was sent successfully.');
                } else {
                    System.debug('The email failed to send: ' + ordresults[0].errors[0].message);
                }
            }
        }
        pendingOrders =getOrders();
        Budget__c kamBudget= getCurrentBudget(ord.KAM__c);   
        kamBudget.Remaining__c = kamBudget.Remaining__c - ord.Total__c;
        kamBudget.Used__c = kamBudget.Used__c + ord.Total__c;
        update kamBudget;
        
        
        EmailTemplate et=[Select id, subject, Body from EmailTemplate where name = 'Order Approved' limit 1];
        String subject = et.Subject;
        system.debug(et.body);
        String body =  et.Body.replace('{!Order__c.Name}', ord.Name);
        if(ord.kam__r.firstname==null ||ord.kam__r.firstname=='null' || ord.kam__r.firstname=='')
        {
            body =  body.replace('{!User.FirstName} {!User.LastName}', ord.kam__r.lastname);
        }
        else
        	body =  body.replace('{!User.FirstName} {!User.LastName}', ord.kam__r.firstname +' ' +ord.kam__r.lastname);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        mail.setTargetObjectId(ord.KAM__c);
        mail.setSenderDisplayName('Salesforce Notification');
        mail.setSaveAsActivity(false);
        mail.setSubject(subject);
        mail.setPlainTextBody(body);
        
        Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {mail};
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        
        if (results[0].success) {
            System.debug('The email was sent successfully.');
        } else {
            System.debug('The email failed to send: ' + results[0].errors[0].message);
        }
    }
    
    public void rejectOrder()
    {
        if (pendingOrders.size()>0){
             for (MOrder__c o : pendingOrders){
            if (o.Id == ordId){
                update o;
            }
        }
        }
       
        
        System.debug('Reject order: '+ordId);
        MOrder__c ord= [select KAM__c, cart__c, cart__r.id, KAM__r.firstname, KAM__r.lastname, status__c, total__c,name from MOrder__c where Id=:ordId];//status
        ord.Status__c='Rejected';
        ord.Approved_Rejected_by__c=UserInfo.getUserId();
        update ord;
        
        cart__c cart= ord.cart__r;
        cart.Status__c='Revise';
        update cart;
        
        List<OrderItem__c> orditems= [select item__c, item__r.availableQty__c, item__r.quantity__c, quantity__c from OrderItem__c where Order__c=: ordId];
        for (OrderItem__c oi : orditems)
        {
            oi.item__r.availableQty__c = oi.item__r.availableQty__c + oi.Quantity__c;
            update oi.item__r;
            //delete oi;
        }
        
        pendingOrders =getOrders();
        Budget__c kamBudget= getCurrentBudget(ord.kam__c);
        kamBudget.Available__c = kamBudget.Available__c + ord.Total__c;
        update kamBudget;
        
        EmailTemplate et=[Select id, subject, Body from EmailTemplate where name = 'Order Rejected' limit 1];
        String subject = et.Subject;
        system.debug(et.body);
        String body =  et.Body.replace('{!Order__c.Name}', ord.Name);
        System.debug(ord.kam__r.firstname);
        if(ord.kam__r.firstname==null ||ord.kam__r.firstname=='null' || ord.kam__r.firstname=='')
        {
            body =  body.replace('{!User.FirstName} {!User.LastName}', ord.kam__r.lastname);
        }
        else
        	body =  body.replace('{!User.FirstName} {!User.LastName}', ord.kam__r.firstname +' ' +ord.kam__r.lastname);
        body =  body.replace('{!Order__c.Link}', URL.getSalesforceBaseUrl().toExternalForm()+ '/'+ord.Id);
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        mail.setTargetObjectId(ord.kam__c);
        mail.setSenderDisplayName('Salesforce Notification');
        mail.setSaveAsActivity(false);
        mail.setSubject(subject);
        mail.setPlainTextBody(body);
        
        Messaging.SingleEmailMessage[] messages =   new List<Messaging.SingleEmailMessage> {mail};
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        
        if (results[0].success) {
            System.debug('The email was sent successfully.');
        } else {
            System.debug('The email failed to send: ' + results[0].errors[0].message);
        }
        
       // delete ord;
    }
    
    private Budget__c getCurrentBudget(Id kam){
        List<Budget__c> budgetList = [SELECT Date_assigned__c, Allocated__c, Available__c, Remaining__c, Used__c, Total__c,
                                      Key_Account_Manager__c, Key_Account_Manager__r.Country, Key_Account_Manager__r.Id  
                                      FROM Budget__c
                                      WHERE Key_Account_Manager__c = :kam
                                      ORDER BY Date_assigned__c DESC];
        if (budgetList.isEmpty()){
            return new Budget__c();
        } else {
            return budgetList.get(0);   
        }                             
    }
}