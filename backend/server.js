const express = require("express");
const mongoose = require("mongoose");
const cors = require("cors");


const app = express();
app.use(cors());
app.use(express.json());


//connection
mongoose.connect("mongodb://localhost:27017/todoapp")
  .then(() => console.log("MongoDB Connected"))
  .catch(err => console.log("DB Error:", err));

//model
const Task = mongoose.model("Task", {
  title: {
    type: String,
    required: true,
    trim: true
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});


// Home
app.get("/", (req, res) => {
  res.send("API is running 🚀");
});

// get all task
app.get("/tasks", async (req, res) => {
  const tasks = await Task.find().sort({ createdAt: -1 });
  res.json(tasks);
});

// create task 
app.post("/tasks", async (req, res) => {
  try {
    const task = new Task({
      title: req.body.title
    });

    const saved = await task.save();
    res.json(saved);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

//update
app.put("/tasks/:id", async (req, res) => {
  const updatedTask = await Task.findByIdAndUpdate(
    req.params.id,
    { title: req.body.title },
    { new: true }
  );

  res.json(updatedTask);
});

// delete task with id 
app.delete("/tasks/:id", async (req, res) => {
  await Task.findByIdAndDelete(req.params.id);
  res.json({ message: "Task deleted" });
});


   

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});