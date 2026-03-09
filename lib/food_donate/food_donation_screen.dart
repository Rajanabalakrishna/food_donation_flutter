import 'package:flutter/material.dart';



class DonateFoodForm extends StatefulWidget {
  const DonateFoodForm({super.key});

  @override
  State<DonateFoodForm> createState() => _DonateFoodFormState();
}

class _DonateFoodFormState extends State<DonateFoodForm> {
  double _freshnessScore = 9.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () {},
        ),
        title: const Text(
          "Donate Food",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 32, height: 8, decoration: BoxDecoration(color: const Color(0xFF13ec6a), borderRadius: BorderRadius.circular(4))),
                const SizedBox(width: 8),
                Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFF13ec6a).withOpacity(0.2), borderRadius: BorderRadius.circular(4))),
                const SizedBox(width: 8),
                Container(width: 8, height: 8, decoration: BoxDecoration(color: const Color(0xFF13ec6a).withOpacity(0.2), borderRadius: BorderRadius.circular(4))),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Manager Details", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                _buildTextField("Manager Full Name", "Mark Thompson"),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(child: _buildTextField("Phone Number", "+1 (555) 0123-456")),
                    const SizedBox(width: 15),
                    Expanded(child: _buildTextField("Alt Phone", "Optional")),
                  ],
                ),

                const SizedBox(height: 30),
                const Text("Pick-up Location", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                TextField(
                  decoration: InputDecoration(
                    hintText: "Search address or use GPS",
                    filled: true,
                    fillColor: const Color(0xFF1c2720),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    suffixIcon: const Icon(Icons.my_location, color: Color(0xFF13ec6a)),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.near_me, size: 18),
                  label: const Text("Use Current Location"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF13ec6a),
                    side: BorderSide(color: const Color(0xFF13ec6a).withOpacity(0.3)),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),

                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Food Items", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFF13ec6a).withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                      child: const Text("2 Items Added", style: TextStyle(color: Color(0xFF13ec6a), fontSize: 10, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                const SizedBox(height: 15),
                _buildFoodCard(),

                const SizedBox(height: 20),
                _buildAddButton(),

                const SizedBox(height: 30),
                _buildTrustBanner(),
              ],
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, String initialValue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextFormField(
          initialValue: initialValue,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1c2720),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white10)),
          ),
        ),
      ],
    );
  }

  Widget _buildFoodCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1c2720),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Stack(
        children: [
          Positioned(left: 0, top: 0, bottom: 0, child: Container(width: 4, color: const Color(0xFF13ec6a))),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("ITEM #1", style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                        Text("Vegetable Biryani", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.delete_outline, color: Colors.white30))
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _buildCounterField("Quantity (kg)", "15")),
                    const SizedBox(width: 15),
                    Expanded(child: _buildTimeField("Prep Time", "18:30", const Color(0xFF13ec6a))),
                  ],
                ),
                const SizedBox(height: 20),
                const Text("Freshness Score", style: TextStyle(color: Colors.white70, fontSize: 12)),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 6,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                  ),
                  child: Slider(
                    value: _freshnessScore,
                    max: 10,
                    min: 1,
                    activeColor: const Color(0xFF13ec6a),
                    onChanged: (v) => setState(() => _freshnessScore = v),
                  ),
                ),
                const SizedBox(height: 15),
                _buildTimeField("Expiry Time (Approx)", "23:30", const Color(0xFFf59e0b)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          height: 50,
          decoration: BoxDecoration(color: const Color(0xFF102217), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white10)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.remove, size: 16, color: Color(0xFF13ec6a))),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.add, size: 16, color: Color(0xFF13ec6a))),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildTimeField(String label, String time, Color accent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 6),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: accent.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: accent.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Icon(Icons.schedule, size: 16, color: accent),
              const SizedBox(width: 8),
              Text(time, style: const TextStyle(fontSize: 14)),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildAddButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10, style: BorderStyle.solid),
      ),
      child: TextButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.add_circle_outline, color: Colors.white30),
        label: const Text("Add Another Food Item", style: TextStyle(color: Colors.white30, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTrustBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF13ec6a).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user, color: Color(0xFF13ec6a), size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Trust Guarantee: Verified NGOs prioritize listings with high freshness scores. Ensure accurate preparation times.",
              style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Positioned(
      bottom: 0, left: 0, right: 0,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF102217).withOpacity(0.8),
          border: const Border(top: BorderSide(color: Colors.white10)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.05),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Save Draft"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF13ec6a),
                  foregroundColor: Colors.black,
                  minimumSize: const Size(0, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 10,
                  shadowColor: const Color(0xFF13ec6a).withOpacity(0.4),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("List Surplus Food", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}