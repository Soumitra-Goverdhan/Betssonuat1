public class itemList {
    public List<Item__c> inactiveItems {get;set;}
    public List<Item__c> activeItems {get;set;}
     public string csvName{get;set;}
    public Blob csv{get;set;}
    String[] csvLines = new String[]{};
    List<Item__c> importItems;
    public String errormsg {get;set;}
    
    public itemList(ApexPages.StandardController cont) 
    {
        activeItems =(List<Item__c> )selectByName('Item__c', 'where Active__c=true');
        inactiveItems =(List<Item__c> )selectByName('Item__c', 'where Active__c=false');
    }
    
    public List<Item__c> selectByName(String objectName,  String additionalFilters)
    {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe()
                                                  .get(objectName).getDescribe().fields.getMap().keySet());
        String fields = String.join(fieldList,',');
        
        return (List<Item__c>)Database.query(
            'SELECT '+fields+' FROM '+objectName+ ' '+additionalFilters
        );
    } 
    
    
    public Pagereference importItemsFromCSV()
    {
        try{
            csvName =csv.toString();
            csvlines = csvName.split('\n');
            system.debug(csvLines.size());
            
            importItems = new List<Item__c>();
            for (Integer j=1;j<csvlines.size();j++)
            {
                system.debug(csvLines[j]);
                String[] inputvalues = new String[]{};
                    inputvalues = csvlines[j].split(',');
                
                Item__c i = new Item__c();
                i.Model_Number__c = inputvalues[0];
                if(inputvalues[1]!='')
                {
                    List<Brand__c> b =[Select id from Brand__c where name=:inputvalues[1]];
                    if(b.size()>0)
                        i.brand__c = b[0].Id;
                    
                }  
                if(inputvalues[2]!='')
                {
                    List<Country__c> c =[Select id from Country__c where name=:inputvalues[2]];
                    if(c.size()>0)
                        i.Country__c = c[0].Id;
                    
                }
                i.Price__c = Decimal.valueOf(inputvalues[3]);
                if(inputvalues[4]!='')
                {
                    List<Item_Type__c> t =[Select id from Item_Type__c where name=:inputvalues[4]];
                    if(t.size()>0)
                        i.Item_Type__c = t[0].Id;
                    
                }
                i.category__c = inputvalues[5];
                i.Name = inputvalues[6];  
                if(inputvalues[7]!='')
                {
                    List<Supplier__c> s =[Select id from Supplier__c where name=:inputvalues[7]];
                    if(s.size()>0)
                        i.supplier__c = s[0].Id;
                }
                i.Quantity__c =0;
                if(inputvalues[8]!='') i.ReOrder_Quantity__c = Integer.valueOf(inputvalues[8]);
                if(inputvalues[9]!='') i.Minimum_Level__c = Integer.valueOf(inputvalues[9]);
                i.Size__c	 = inputvalues[10];
                i.Colour__c = inputvalues[11];
                if(inputvalues[12]!='') i.Expiry_Date__c= Date.valueOf(inputvalues[12]);
                if(inputvalues[13].trim()=='true') i.Active__c= true; else i.Active__c=false;
                system.debug(inputvalues[13]);
                system.debug(i.active__c);
                importItems.add(i);
                activeItems =(List<Item__c> )selectByName('Item__c', 'where Active__c=true');
                inactiveItems =(List<Item__c> )selectByName('Item__c', 'where Active__c=false');
                
            }
        }
        catch(Exception e){
            ApexPages.Message error = new ApexPages.Message(ApexPages.severity.ERROR,'An error has occured reading the CSV file'+e.getMessage());
            system.debug(error);
            errormsg='Failed to read CSV file ';
            return null;
        }       
        try{
            insert importItems;
        }
        catch (Exception e)
        {
            ApexPages.Message error = new ApexPages.Message(ApexPages.severity.ERROR,'An error has occured reading the CSV file'+e.getMessage());
            system.debug(error);            
            errormsg='Failed to import Items ';
            return null;
            
        }    
        PageReference pageRef = new PageReference('/one/one.app#/n/Inventory');
        pageRef.setRedirect(true);
        return pageref;
    }
    
    
    public PageReference updateStockLevels(){
        Setting__c setting=[Select update_stock_Levels__c	 from Setting__c where name='Main' ][0] ;
        List<Supplier__c> supp= [select name,email__c from supplier__c ];
        for(Supplier__c s : supp)
        {
            Boolean sendEmail=false;
            String body = 'Hi, \n\nKindly update the following Betsson group merchandise in stock as follows:\n\n';
            List<Item__c> items =[Select Model_Number__c, item_type__c, item_type__r.name, size__c, colour__c, ReOrder_Quantity__c,AvailableQty__c, Quantity__c,name, supplier__c from Item__c where Active__c=true and Supplier__c=:s.id and ReOrder_Quantity__c > 0];
            for(Item__c item: items)
            { 
                sendEmail=true;
                body+='Model Number: '+item.Model_Number__c +'\n';
                body+='Description: '+item.name +'\n';
                if(item.item_type__r.name=='Clothing')
                {
                    body+='Size: '	 + item.size__c			+'\n';
                    body+='Colour: ' + item.colour__c			+'\n';
                }
                body+='Order Quantity: '+item.ReOrder_Quantity__c +'\n\n';
                item.Quantity__c = item.Quantity__c  + item.ReOrder_Quantity__c;
                item.AvailableQty__c = item.AvailableQty__c  + item.ReOrder_Quantity__c;
                item.ReOrder_Quantity__c=0;
                update item;
            }
            
            if(sendEmail==true)
            {
                String[] add=setting.update_stock_Levels__c.split(',');
                body+='Thanks and Regards,\nBetsson Group.\n\nFor further information, kindly contact '+ add[0];
                
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                mail.toAddresses = new String[] {s.email__c};
                mail.ccAddresses=add;
                mail.setSenderDisplayName('Salesforce Notification');
                mail.setSaveAsActivity(false);
                mail.setSubject('Stock Re-order');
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
        
        PageReference pageRef = new PageReference('/one/one.app#/n/Inventory');
        pageRef.setRedirect(true);
        return pageref;
    } 
    
}