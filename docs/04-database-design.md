# 15 Firestore koleksiyonu
Tüm dokümanlar createdAt,updatedAt:Timestamp; immutable createdAt, serverTimestamp updates. ID doc.id; strings required 1..120 (description/message/comment/note <=1000, phone <=25); nullable explicit null; int money 0..1e9. Types, field allowlists, immutable owner/FK, enum checks in rules. 
1 users/{uid}: displayName,email,role:couple|organizer|vendor|admin,desiredRole:couple|vendor|organizer,active:bool. own displayName only update, role/active admin.
2 events/{id}: ownerUid,organizerUid?,title,dateKey,city,archived:bool. dateKey immutable, owner fixed; date display derived from dateKey; organizer active approved role. archive no delete.
3 venues/{id}: vendorUid,name,city,address,capacity:int 1..10000,active:bool.
4 vendors/{uid}: name,nameNormalized,city,category:venue|photo|catering|music|decor,description,active:bool.
5 vendor_services/{id}: vendorUid,venueId?,name,category same enum,priceMinor:int,active:bool,description. venue belongs same vendor, immutable service FK.
6 quotes/{eventId_serviceId_dateKey}: eventId,vendorUid,serviceId,dateKey,message,status:requested|offered|rejected|accepted,offeredPriceMinor:int?,offeredAt:Timestamp?. dateKey == event.dateKey, service owner verified. service active when request. price only vendor offer, frozen after. 
7 bookings/{slotId}: eventId,vendorUid,serviceId,quoteId,dateKey,venueId?,priceMinor:int,status:confirmed|cancelled|completed. slotId v_venueId_dateKey or s_serviceId_dateKey. accepted quote + booking create atomic, getAfter both sides, prevent overwrites. price from offered quote. Date and refs immutable.
8 guests/{id}: eventId,name,phone?,tableId?,rsvpStatus:pending|accepted|declined.
9 rsvps/{guestId}: eventId,guestId,status same enum,respondedAt:Timestamp?. guest and mirror atomic create/update/delete; seated guest must remain accepted.
10 tables/{id}: eventId,name,capacity:int 1..12,guestIds:list<string> distinct, lastChangedGuestId:string?. initial empty. one add/remove per transaction with guests.tableId change; getAfter both directions, exact set diff one ID; no oversize or duplicate. remove then assign for move; delete empty.
11 budgets/{eventId_category}: eventId,category:venue|photo|catering|music|decor|other,limitMinor:int. no delete; zero allowed.
12 expenses/{id}: eventId,budgetId,category,title,amountMinor:int>0,expenseDate:Timestamp. linked same event/category.
13 tasks/{id}: eventId,title,description,dueAt:Timestamp,assigneeUid?,status:pending|in_progress|done. assignee event owner or organizer.
14 payments/{id}: eventId,bookingId,amountMinor:int>0,method:cash|transfer|card,paidAt:Timestamp,note. same event booking; no new cancelled; overpaid warning, not true payment gateway.
15 reviews/{bookingId}: eventId,vendorUid,bookingId,rating:int1..5,comment,visible:bool. completed booking, own create/update rating/comment; admin visibility.
All event-child writes require existing nonarchived event. Vendor catalog deletion via deactivate; all refs validate. Totals derived, not stored. Deterministic IDs use generated IDs without underscore separator collision (Firestore auto IDs).
