/**
 * @description       : 
 * @author            : Thiago Balancin
 * @group             : 
 * @last modified on  : 07-06-2021
 * @last modified by  : Thiago Balancin
 * Modifications Log 
 * Ver   Date         Author            Modification
 * 1.0   07-06-2021   Thiago Balancin   Initial Version
**/
@isTest//(SeeAllData=true)

public class TestEmailClass{
    
    //Test: Contact exists for brand
    static testMethod void TestInBoundEmail(){
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
       
       
        email.subject = 'Test  Contact';
        email.plainTextBody = 'This is a test email';
        email.toAddresses= new List<String>();
        email.toAddresses.Add('tasha.attard@betssongroup.com');
        email.fromAddress = 'loyalty-a@betsson.com';
        email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
        
        System.assert(email.toAddresses !=null);
        System.assert(email.binaryAttachments == null);
        System.assert(email.textAttachments == null);
                
        CreateEmailTasks emailtasks = new CreateEmailTasks();
        System.assert(email != null);
        System.assert(env != null);
        
        emailtasks.handleInboundEmail(email,env);
    
    }
    
    // Test: Contact does not exist
    static testMethod void TestInBoundEmail2(){
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
            
        email.subject = 'Test';
        email.plainTextBody = 'This is a test email';
        email.toAddresses= new List<String>();
        email.toAddresses.Add('ta@betssongroup.com');
        email.fromAddress = 'loyalty@betsafe.com';
        email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
        
        System.assert(email.toAddresses !=null);
        System.assert(email.binaryAttachments == null);
        System.assert(email.textAttachments == null);
        
        
        CreateEmailTasks emailtasks = new CreateEmailTasks();
        System.assert(email != null);
        System.assert(env != null);
        
        emailtasks.handleInboundEmail(email,env);
    }
    
    //Test: multiple to addresses, both contacts exist 
     static testMethod void TestInBoundEmail3(){
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();   
       
        email.subject = 'Test';
        email.plainTextBody = 'This is a test email';
        email.toAddresses= new List<String>();
        email.toAddresses.Add('tasha.attard@betssongroup.com');
        email.toAddresses.Add('b.group@example.com');
        email.fromAddress = 'loyalty@betsson.com';
        email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
        
        System.assert(email.toAddresses.size() == 2);
        System.assert(email.toAddresses !=null);
        System.assert(email.binaryAttachments == null);
        System.assert(email.textAttachments == null);
        
        CreateEmailTasks emailtasks = new CreateEmailTasks();
        System.assert(email != null);
        System.assert(env != null);
        
        emailtasks.handleInboundEmail(email,env);
    }
    
    //Test: Binary Attachment (Contact exists)
     static testMethod void TestInBoundEmail4(){
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
       Messaging.InboundEmail.BinaryAttachment a = new Messaging.InboundEmail.BinaryAttachment();
       
        email.subject = 'Test';
        email.plainTextBody = 'This is a test email';
        email.toAddresses= new List<String>();
        email.toAddresses.Add('tasha.attard@betssongroup.com');
        email.fromAddress = 'loyalty@betsson.com';
        email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p><img src="cid:myattach@fdsfds" alt="Mountain View" style="width:304px;height:228px;"></body></html>';
        
        a.body = blob.valueOf('test');
        a.fileName = 'myattach';
        a.mimeTypeSubType = 'plain/txt';
        
        email.binaryAttachments = new Messaging.inboundEmail.BinaryAttachment[] {a};
                       
        CreateEmailTasks emailtasks = new CreateEmailTasks();
        System.assert(email != null);
        System.assert(env != null);
        
        emailtasks.handleInboundEmail(email,env);
    }
    
    //Test: Test Attachment (Contact exists)
    static testMethod void TestInBoundEmail5(){
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
       Messaging.InboundEmail.TextAttachment a = new Messaging.InboundEmail.TextAttachment();
       
        email.subject = 'Test';
        email.plainTextBody = 'This is a test email';
        email.toAddresses= new List<String>();
        email.toAddresses.Add('tasha.attard@betssongroup.com');
        email.fromAddress = 'loyalty@betsson.com';
        email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
        
        a.body = 'test';
        a.fileName = 'my attachment';
        a.mimeTypeSubType = 'plain/txt';
        
        email.textAttachments= new Messaging.inboundEmail.TextAttachment[] {a};
                        
        CreateEmailTasks emailtasks = new CreateEmailTasks();
        System.assert(email != null);
        System.assert(env != null);
        
        emailtasks.handleInboundEmail(email,env);
    }
    
    //Test: Contact exists for brand
    static testMethod void TestInBoundEmail6(){
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        Account a = new Account(); 
        a.Name = 'Tasha Attard';
        a.RecordTypeId='0122400000111AaAAI';
        insert a; 
        
        Contact c= new Contact();
        c.FirstName = 'Tasha';
        c.LastName = 'Attard';
        c.Brand_Name__c = 'a042400000QNjvCAAT';
        c.Country__c = 'a092400001gTA89AAG';
        c.OwnerId = '00524000007TYghAAG';
        c.AccountId = a.Id;
        c.Email = 'tasha.attard@betssongroup.com';
        insert c;
              
        email.subject = 'Test  Contact';
        email.plainTextBody = 'This is a test email';
        email.toAddresses= new List<String>();
        email.toAddresses.Add('tasha.attard@betssongroup.com');
        email.fromAddress = 'loyalty-a@betsson.com';
        email.htmlBody = '<!DOCTYPE html><html><body><h1>This is a Heading</h1><p>This is a paragraph.</p></body></html>';
        
        System.assert(email.toAddresses !=null);
        System.assert(email.binaryAttachments == null);
        System.assert(email.textAttachments == null);
                
        CreateEmailTasks emailtasks = new CreateEmailTasks();
        System.assert(email != null);
        System.assert(env != null);
        
        emailtasks.handleInboundEmail(email,env);
    
    }
}