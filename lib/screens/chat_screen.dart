import 'package:flutter/material.dart';
import '../widgets/recommendation_card.dart';
import 'dart:convert'; // Added for JSON
import 'package:http/http.dart' as http; // Added for API calls
import 'package:flutter/material.dart';
import '../widgets/recommendation_card.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class ChatMessage {
  final String text;
  final bool isUser;
  final List<Map<String, dynamic>>? recommendations;
  final DateTime timestamp;

  ChatMessage({
    required this.text, 
    required this.isUser, 
    this.recommendations,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class _ChatScreenState extends State<ChatScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  
  late AnimationController _typingAnimationController;
  bool _isTyping = false;
  
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "👋 Hi! I'm YumAI, your personal dining assistant. What type of cuisine are you in the mood for today?",
      isUser: false,
      timestamp: DateTime.now().subtract(const Duration(seconds: 30)),
    )
  ];

  // Color palette from LoginScreen
  static const Color _primaryRed = Color(0xFFE53935);
  static const Color _primaryBlue = Color(0xFF1E88E5);
  static const Color _secondaryColor = Color(0xFF2C3E50);
  static const Color _backgroundColor = Color(0xFFF5F7FA);
  static const Color _userBubbleColor = Color(0xFFE53935);
  static const Color _botBubbleColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _typingAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _typingAnimationController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // void _sendMessage() async {
  //   if (_messageController.text.trim().isEmpty) return;

  //   final userText = _messageController.text;
    
  //   setState(() {
  //     _messages.add(ChatMessage(
  //       text: userText, 
  //       isUser: true,
  //     ));
  //     _messageController.clear();
  //     _isTyping = true;
  //   });
  //   _scrollToBottom();
  //   _focusNode.unfocus();

  //   // Simulate typing delay
  //   await Future.delayed(const Duration(milliseconds: 800));

  //   // Mocking the NLP and Recommendation Engine backend processing
  //   setState(() {
  //     _isTyping = false;
      
  //     final lowerText = userText.toLowerCase();
      
  //     if (lowerText.contains("italian") || lowerText.contains("pizza") || lowerText.contains("pasta")) {
  //       _messages.add(ChatMessage(
  //         text: "🍕 **Italian cravings?** I've found some amazing spots with authentic Italian flavors!",
  //         isUser: false,
  //         recommendations: [
  //           {"name": "Pizza Cave", "rating": 4.5, "price": "₹250 for one", "location": "Agra", "dish": "Wood-fired Margherita", "reviews": 1289, "eta": "25-30 min", "image": "🍕", "discount": "20% OFF"},
  //           {"name": "Laziz Pizza", "rating": 4.4, "price": "₹220 for one", "location": "Agra", "dish": "Farmhouse Pizza", "reviews": 2341, "eta": "20-25 min", "image": "🍕"},
  //           {"name": "Kings Pizza", "rating": 4.2, "price": "₹210 for one", "location": "Agra", "dish": "Cheese Burst Pizza", "reviews": 1876, "eta": "30-35 min", "image": "🍕"},
  //           {"name": "Big Crust", "rating": 4.1, "price": "₹230 for one", "location": "Agra", "dish": "Pepperoni Slice", "reviews": 1543, "eta": "15-20 min", "image": "🍕"},
  //           {"name": "Luigi's Trattoria", "rating": 4.9, "price": "₹1200 for two", "location": "Downtown", "dish": "Truffle Mushroom Pasta", "reviews": 3456, "eta": "35-40 min", "image": "🍝", "discount": "15% OFF"},
  //         ],
  //       ));
  //     } 
  //     else if (lowerText.contains("indian") || lowerText.contains("desi") || lowerText.contains("curry") || lowerText.contains("thali")) {
  //       _messages.add(ChatMessage(
  //         text: "🇮🇳 **Indian cuisine it is!** Here are some highly recommended spots with authentic flavors:",
  //         isUser: false,
  //         recommendations: [
  //           {"name": "GMB - Gopika", "rating": 4.8, "price": "₹350 for one", "location": "Agra", "dish": "Special Thali", "reviews": 4567, "eta": "20-25 min", "image": "🍛", "discount": "10% OFF"},
  //           {"name": "Bhagat Halwai", "rating": 4.7, "price": "₹280 for one", "location": "Agra", "dish": "Chole Bhature", "reviews": 3890, "eta": "15-20 min", "image": "🍛"},
  //           {"name": "Shree Bankey", "rating": 4.6, "price": "₹320 for one", "location": "Agra", "dish": "Paneer Butter Masala", "reviews": 2987, "eta": "25-30 min", "image": "🍛"},
  //           {"name": "Goverdhan", "rating": 4.4, "price": "₹290 for one", "location": "Agra", "dish": "Dal Makhani", "reviews": 2345, "eta": "20-25 min", "image": "🍛"},
  //           {"name": "Manoj Restaurant", "rating": 4.5, "price": "₹310 for one", "location": "Agra", "dish": "Kadai Paneer", "reviews": 1876, "eta": "25-30 min", "image": "🍛"},
  //           {"name": "Bikanervala", "rating": 4.6, "price": "₹300 for one", "location": "Agra", "dish": "Raj Kachori", "reviews": 3456, "eta": "15-20 min", "image": "🥘"},
  //           {"name": "Shiv Bhojnalaya", "rating": 4.2, "price": "₹180 for one", "location": "Agra", "dish": "Aloo Paratha", "reviews": 1567, "eta": "10-15 min", "image": "🥘"},
  //         ],
  //       ));
  //     } 
  //     else if (lowerText.contains("burger") || lowerText.contains("fast food") || lowerText.contains("chicken")) {
  //       _messages.add(ChatMessage(
  //         text: "🍔 **Fast food cravings?** Check out these popular spots with quick delivery:",
  //         isUser: false,
  //         recommendations: [
  //           {"name": "Burger King", "rating": 4.5, "price": "₹250 for one", "location": "Agra", "dish": "Crispy Veg Whopper", "reviews": 5678, "eta": "20-25 min", "image": "🍔", "discount": "25% OFF"},
  //           {"name": "KFC", "rating": 4.4, "price": "₹350 for one", "location": "Agra", "dish": "Zinger Burger", "reviews": 7890, "eta": "25-30 min", "image": "🍗"},
  //           {"name": "Mama Chicken", "rating": 4.3, "price": "₹280 for one", "location": "Agra", "dish": "Fried Chicken Wings", "reviews": 3456, "eta": "30-35 min", "image": "🍗"},
  //           {"name": "McDonald's", "rating": 4.4, "price": "₹220 for one", "location": "Agra", "dish": "McSpicy Burger", "reviews": 6543, "eta": "15-20 min", "image": "🍔"},
  //         ],
  //       ));
  //     } 
  //     else if (lowerText.contains("bakery") || lowerText.contains("cake") || lowerText.contains("dessert")) {
  //       _messages.add(ChatMessage(
  //         text: "🍰 **Sweet tooth alert!** Here are the top-rated dessert spots with heavenly treats:",
  //         isUser: false,
  //         recommendations: [
  //           {"name": "Campus Bakers", "rating": 4.8, "price": "₹300 for one", "location": "Agra", "dish": "Chocolate Truffle Cake", "reviews": 4567, "eta": "25-30 min", "image": "🍰", "discount": "10% OFF"},
  //           {"name": "Cake Wala", "rating": 4.3, "price": "₹220 for one", "location": "Agra", "dish": "Pineapple Cake", "reviews": 2345, "eta": "20-25 min", "image": "🍰"},
  //           {"name": "Kwality Walls", "rating": 4.6, "price": "₹150 for one", "location": "Agra", "dish": "Cornetto Double Chocolate", "reviews": 3890, "eta": "10-15 min", "image": "🍦"},
  //           {"name": "Naturals Ice Cream", "rating": 4.7, "price": "₹200 for one", "location": "Agra", "dish": "Tender Coconut Ice Cream", "reviews": 5123, "eta": "15-20 min", "image": "🍦"},
  //         ],
  //       ));
  //     } 
  //     else if (lowerText.contains("chinese") || lowerText.contains("noodles") || lowerText.contains("momos")) {
  //       _messages.add(ChatMessage(
  //         text: "🥢 **Chinese/Asian cuisine coming right up!** These places have excellent reviews:",
  //         isUser: false,
  //         recommendations: [
  //           {"name": "Golden Dragon", "rating": 4.8, "price": "₹800 for two", "location": "Uptown", "dish": "Spicy Ramen Bowls", "reviews": 3456, "eta": "35-40 min", "image": "🍜", "discount": "20% OFF"},
  //           {"name": "Wok & Roll", "rating": 4.6, "price": "₹550 for two", "location": "Downtown", "dish": "Hakka Noodles", "reviews": 2890, "eta": "30-35 min", "image": "🥡"},
  //           {"name": "Dragon Hut", "rating": 4.4, "price": "₹400 for two", "location": "Midtown", "dish": "Chicken Steamed Momos", "reviews": 2345, "eta": "25-30 min", "image": "🥟"},
  //           {"name": "Mainland China", "rating": 4.7, "price": "₹900 for two", "location": "Agra", "dish": "Schezwan Fried Rice", "reviews": 4123, "eta": "35-40 min", "image": "🍚"},
  //         ],
  //       ));
  //     } 
  //     else if (lowerText.contains("agra")) {
  //       _messages.add(ChatMessage(
  //         text: "🏰 **Agra's food scene is legendary!** Here are the absolute best spots across cuisines:",
  //         isUser: false,
  //         recommendations: [
  //           {"name": "Campus Bakers", "rating": 4.8, "price": "₹300 for one", "location": "Agra", "dish": "Chocolate Truffle Cake", "reviews": 4567, "eta": "25-30 min", "image": "🍰", "discount": "10% OFF"},
  //           {"name": "GMB - Gopika", "rating": 4.8, "price": "₹350 for one", "location": "Agra", "dish": "Special Thali", "reviews": 4567, "eta": "20-25 min", "image": "🍛"},
  //           {"name": "Burger King", "rating": 4.5, "price": "₹250 for one", "location": "Agra", "dish": "Crispy Veg Whopper", "reviews": 5678, "eta": "20-25 min", "image": "🍔"},
  //           {"name": "Pizza Cave", "rating": 4.5, "price": "₹250 for one", "location": "Agra", "dish": "Wood-fired Margherita", "reviews": 1289, "eta": "25-30 min", "image": "🍕"},
  //         ],
  //       ));
  //     } 
  //     else if (lowerText.contains("hi") || lowerText.contains("hello")) {
  //       _messages.add(ChatMessage(
  //         text: "👋 Hello again! I'm here to help you find the perfect meal. What are you craving today? You can ask for specific cuisines like 'Indian', 'Chinese', 'Italian', or 'Bakery'!",
  //         isUser: false,
  //       ));
  //     }
  //     else if (lowerText.contains("thank")) {
  //       _messages.add(ChatMessage(
  //         text: "😊 You're very welcome! Enjoy your meal! Let me know if you need anything else.",
  //         isUser: false,
  //       ));
  //     }
  //     else {
  //       _messages.add(ChatMessage(
  //         text: "🤔 I want to help you find the perfect meal! Could you be more specific?\n\n**Try asking for:**\n• Indian (thali, curry)\n• Chinese (noodles, momos)\n• Italian (pizza, pasta)\n• Fast Food (burger, fries)\n• Bakery & Desserts\n• Or type 'Agra' for top spots!", 
  //         isUser: false
  //       ));
  //     }
  //   });
  //   _scrollToBottom();
  // }
  // void _sendMessage() async {
  //   if (_messageController.text.trim().isEmpty) return;

  //   final userText = _messageController.text;
    
  //   setState(() {
  //     _messages.add(ChatMessage(
  //       text: userText, 
  //       isUser: true,
  //     ));
  //     _messageController.clear();
  //     _isTyping = true;
  //   });
  //   _scrollToBottom();
  //   _focusNode.unfocus();

  //   try {
  //     // 1. Define your backend URL (Use 10.0.2.2 for Android Emulator, 127.0.0.1 for iOS/Web)
  //     final url = Uri.parse('http://10.175.27.154:8000/api/recommendations');

  //     // 2. Make the HTTP POST request to your FastAPI backend
  //     // Using dummy coordinates (Madurai, India) since your backend requires them. 
  //     // Later, you can use the 'geolocator' package to get the user's real location!
  //     final response = await http.post(
  //       url,
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({
  //         'latitude': 9.9252, 
  //         'longitude': 78.1198
  //       }),
  //     );

  //     // 3. Check if the request was successful
  //     if (response.statusCode == 200) {
  //       final data = jsonDecode(response.body);
  //       final List<dynamic> apiRecommendations = data['recommendations'];

  //       // 4. Map the API response keys to the keys your RecommendationCard expects
  //       final mappedRecommendations = apiRecommendations.map((rec) => {
  //         "name": rec["name"] ?? "Unknown",
  //         "rating": rec["rating"] ?? 0.0,
  //         "price": "Price varies", // Your API doesn't return price yet, so we use a fallback
  //         "location": rec["address"] ?? "Unknown location", // Mapping 'address' to 'location'
  //         "dish": rec["cuisine"] ?? "Local cuisine", // Mapping 'cuisine' to 'dish'
  //         "image": "🍽️", // Fallback emoji if you aren't rendering the actual image URL yet
  //       }).toList();

  //       setState(() {
  //         _isTyping = false;
  //         _messages.add(ChatMessage(
  //           text: "Here are some top-rated spots I found for you:",
  //           isUser: false,
  //           recommendations: mappedRecommendations,
  //         ));
  //       });
  //     } else {
  //       // Handle server errors (e.g., 500 Internal Server Error)
  //       setState(() {
  //         _isTyping = false;
  //         _messages.add(ChatMessage(
  //           text: "I'm sorry, I ran into an issue finding restaurants right now. (Error ${response.statusCode})",
  //           isUser: false,
  //         ));
  //       });
  //     }
  //   } catch (e) {
  //     // Handle network errors (e.g., backend is not running)
  //     setState(() {
  //       _isTyping = false;
  //       _messages.add(ChatMessage(
  //         text: "I couldn't connect to the server. Please make sure your FastAPI backend is running!",
  //         isUser: false,
  //       ));
  //     });
  //   }
    
  //   _scrollToBottom();
  // }
  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userText = _messageController.text;
    
    // 1. Add the user's message to the chat UI immediately
    setState(() {
      _messages.add(ChatMessage(
        text: userText, 
        isUser: true,
      ));
      _messageController.clear();
      _isTyping = true; // Show the typing indicator
    });
    _scrollToBottom();
    _focusNode.unfocus();

    try {
      // 2. Define your backend URL 
      final url = Uri.parse('http://10.175.27.154:8000/api/recommendations');

      // 3. Make the HTTP POST request to your updated FastAPI backend
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'latitude': 11.0168,  
          'longitude': 76.9558,
          'prompt': userText,  // <-- THIS IS YOUR NEW FIELD passing the chat message!
        }),
      );

      // 4. Check if the request was successful
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> apiRecommendations = data['recommendations'];

        // 5. Map the API response to match the RecommendationCard format
        final mappedRecommendations = apiRecommendations.map((rec) => {
          "name": rec["name"] ?? "Unknown",
          "rating": (rec["rating"] ?? 4.0).toDouble(), // Ensure it is a double
          "location": rec["address"] ?? "Madurai City", 
          "dish": rec["cuisine"] ?? "Specialty", 
          "image": rec["image"] ?? "🍽️",
          
          // Dummy fallbacks for UI fullness since the API doesn't return these yet
          "price": "Price varies",
          "reviews": 1500,
          "eta": "25-30 min",
        }).toList();

        // 6. Update the UI with the AI's response
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            text: "Here are the best spots I found for your craving:",
            isUser: false,
            recommendations: mappedRecommendations,
          ));
        });
      } else {
        // Handle server errors (e.g., if CrewAI fails)
        setState(() {
          _isTyping = false;
          _messages.add(ChatMessage(
            text: "I'm sorry, I ran into an issue finding restaurants right now. (Error ${response.statusCode})",
            isUser: false,
          ));
        });
      }
    } catch (e) {
      // Handle network connection errors
      setState(() {
        _isTyping = false;
        _messages.add(ChatMessage(
          text: "I couldn't connect to the server. Please make sure your FastAPI backend is running! Error: $e",
          isUser: false,
        ));
      });
    }
    
    _scrollToBottom();
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: _secondaryColor,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                _primaryRed.withOpacity(0.05),
              ],
            ),
          ),
        ),
        title: Row(
          children: [
            // Animated Logo
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0.8, end: 1.0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.elasticOut,
              builder: (context, double value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_primaryRed, _primaryBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryRed.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.restaurant_menu,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [_primaryRed, _primaryBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds),
                  child: const Text(
                    'YumAI Assistant',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.5),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Online • Ready to help',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Icon(Icons.more_vert, color: _secondaryColor),
              onPressed: () {
                _showMenuOptions(context);
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick Suggestions Chips
          Container(
            height: 50,
            margin: const EdgeInsets.only(top: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildSuggestionChip('🍕 Pizza', Icons.local_pizza),
                _buildSuggestionChip('🍛 Indian', Icons.restaurant),
                _buildSuggestionChip('🍔 Burger', Icons.lunch_dining),
                _buildSuggestionChip('🍜 Chinese', Icons.ramen_dining),
                _buildSuggestionChip('🍰 Dessert', Icons.cake),
                _buildSuggestionChip('🏰 Agra', Icons.location_city),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                
                final msg = _messages[index];
                return _buildMessageBubble(msg);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String label, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            _messageController.text = label.split(' ')[1];
            _sendMessage();
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  _primaryRed.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _primaryRed.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: _primaryRed),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: _secondaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMenuOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.all(12),
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Menu Options',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ),
            _buildMenuTile(Icons.history, 'Chat History', () {}),
            _buildMenuTile(Icons.favorite, 'Favorite Restaurants', () {}),
            _buildMenuTile(Icons.settings, 'Settings', () {}),
            _buildMenuTile(Icons.help, 'Help & Support', () {}),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_primaryRed.withOpacity(0.1), _primaryBlue.withOpacity(0.1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: _primaryRed),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          color: Color(0xFF2C3E50),
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!msg.isUser) ...[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [_primaryRed, _primaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _primaryRed.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Text(
                  'AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.75,
                  ),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: msg.isUser
                        ? LinearGradient(
                            colors: [_primaryRed, _primaryRed.withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: msg.isUser ? null : _botBubbleColor,
                    borderRadius: BorderRadius.circular(20).copyWith(
                      bottomRight: msg.isUser ? const Radius.circular(4) : const Radius.circular(20),
                      bottomLeft: !msg.isUser ? const Radius.circular(4) : const Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: msg.isUser 
                            ? _primaryRed.withOpacity(0.2)
                            : Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!msg.isUser && msg.recommendations != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(
                                Icons.emoji_events,
                                color: _primaryRed,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Recommended for you',
                                style: TextStyle(
                                  color: _primaryRed,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        msg.text,
                        style: TextStyle(
                          color: msg.isUser ? Colors.white : _secondaryColor,
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatTime(msg.timestamp),
                        style: TextStyle(
                          color: msg.isUser ? Colors.white.withOpacity(0.7) : Colors.grey[500],
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                if (msg.recommendations != null && msg.recommendations!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: msg.recommendations!.map((rec) {
                          return Container(
                            width: 300,
                            margin: const EdgeInsets.only(right: 12),
                            child: RecommendationCard(data: rec),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (msg.isUser) ...[
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_secondaryColor, _secondaryColor.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _secondaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_primaryRed, _primaryBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: _primaryRed.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Center(
              child: Text(
                'AI',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _botBubbleColor,
              borderRadius: BorderRadius.circular(20).copyWith(
                bottomLeft: const Radius.circular(4),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Row(
              children: [
                _buildTypingDot(0),
                _buildTypingDot(0.3),
                _buildTypingDot(0.6),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingDot(double delay) {
    return AnimatedBuilder(
      animation: _typingAnimationController,
      builder: (context, child) {
        double value = (_typingAnimationController.value - delay) % 1.0;
        double size = 8.0;
        if (value < 0.3) {
          size = 8.0 + (4.0 * (value / 0.3));
        } else if (value < 0.6) {
          size = 12.0 - (4.0 * ((value - 0.3) / 0.3));
        }
        return Container(
          width: size,
          height: size,
          margin: const EdgeInsets.only(right: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_primaryRed, _primaryBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _primaryRed.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      focusNode: _focusNode,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: "Ask for cuisine recommendations...",
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_primaryRed, _primaryBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _primaryRed.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _sendMessage,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  child: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}