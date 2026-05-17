# Aether Project

A high-concurrency event app.

## Cost Optimization Strategy

**If 10,000 players are chatting in the engagement box at once, how would you structure the Firebase queries to avoid a massive 'Read' cost bill?**

To avoid massive 'Read' costs with 10,000 players chatting simultaneously, switching to Firebase Realtime Database is a financial lifesaver because it charges you for the actual data bandwidth used (GB downloaded) rather than hitting you with a bill for every single document read like Firestore does. By moving the heavy chat traffic to RTDB, those 10,000 players are just downloading tiny text strings, which costs pennies compared to the absolute nightmare of racking up billions of individual Firestore reads.